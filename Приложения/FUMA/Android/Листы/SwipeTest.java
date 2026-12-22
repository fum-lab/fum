package org.fum.fuma;

import android.app.Activity;
import android.app.Instrumentation;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Rect;
import android.os.Bundle;
import android.os.SystemClock;
import android.view.InputDevice;
import android.view.KeyEvent;
import android.view.MotionEvent;
import android.view.View;
import android.view.ViewGroup;

// Доставляем настоящие MotionEvent через окно отдельной копии приложения.
public final class SwipeTest extends Instrumentation {
    private Activity activity;
    private View window;
    private long start;
    private final MotionEvent.PointerProperties[] props=new MotionEvent.PointerProperties[3];
    private final MotionEvent.PointerCoords[] coords=new MotionEvent.PointerCoords[3];
    @Override public void onCreate(Bundle args) { super.onCreate(args); start(); }
    private void send(int action,int count,float dx) {
        send(action,count,dx,dx);
    }
    private void send(int action,int count,float first,float second) {
        send(action,count,first,second,0);
    }
    private void send(int action,int count,float first,float second,int flags) {
        long now=SystemClock.uptimeMillis();
        if (action==MotionEvent.ACTION_DOWN) start=now;
        for (int i=0;i<count;i++) {
            props[i]=new MotionEvent.PointerProperties();
            props[i].id=i;
            props[i].toolType=MotionEvent.TOOL_TYPE_FINGER;
            coords[i]=new MotionEvent.PointerCoords();
            coords[i].x=window.getWidth()*(0.5f+i*0.06f+(i==0?first:second));
            coords[i].y=window.getHeight()*(0.32f+i*0.08f);
            coords[i].pressure=1;
            coords[i].size=0.1f;
        }
        MotionEvent e=MotionEvent.obtain(start,now,action,count,props,coords,0,0,1,1,0,0,
                                        InputDevice.SOURCE_TOUCHSCREEN,flags);
        try {
            if (!activity.dispatchTouchEvent(e)) throw new AssertionError("event "+action);
        } finally { e.recycle(); }
    }
    private Bitmap photo() {
        int w=window.getWidth(),h=window.getHeight();
        Bitmap b=Bitmap.createBitmap(w,h/10,Bitmap.Config.ARGB_8888);
        Canvas canvas=new Canvas(b);
        canvas.translate(0,-h*3/5);
        window.draw(canvas);
        return b;
    }
    private void pair(float dx) {
        send(MotionEvent.ACTION_DOWN,1,0);
        send(MotionEvent.ACTION_POINTER_DOWN | (1<<MotionEvent.ACTION_POINTER_INDEX_SHIFT),2,0);
        send(MotionEvent.ACTION_MOVE,2,dx);
    }
    private void release(float dx,int first) {
        send(MotionEvent.ACTION_POINTER_UP | (first<<MotionEvent.ACTION_POINTER_INDEX_SHIFT),2,dx);
        props[0]=props[1-first];
        coords[0]=coords[1-first];
        MotionEvent e=MotionEvent.obtain(start,SystemClock.uptimeMillis(),MotionEvent.ACTION_UP,1,
                props,coords,0,0,1,1,0,0,InputDevice.SOURCE_TOUCHSCREEN,0);
        try { activity.dispatchTouchEvent(e); } finally { e.recycle(); }
    }
    private Bitmap capture(View screen) {
        Bitmap frame=Bitmap.createBitmap(screen.getWidth(),screen.getHeight(),Bitmap.Config.ARGB_8888);
        screen.draw(new Canvas(frame));
        return frame;
    }
    private void checkBatch(View screen) {
        int[] origin=new int[2];
        screen.getLocationInWindow(origin);
        float x=origin[0]+screen.getWidth()*0.15f,y=origin[1]+screen.getHeight()*0.905f;
        Bitmap before=capture(screen);
        for (int attempt=0;attempt<2;attempt++) {
            long t=SystemClock.uptimeMillis()-4;
            MotionEvent down=MotionEvent.obtain(t,t,MotionEvent.ACTION_DOWN,x,y,0);
            MotionEvent move=MotionEvent.obtain(t,t+1,MotionEvent.ACTION_MOVE,x+screen.getWidth()/3,y,0);
            MotionEvent up=MotionEvent.obtain(t,t+3,MotionEvent.ACTION_UP,x,y,0);
            try {
                activity.dispatchTouchEvent(down);
                if (attempt==0) {
                    move.addBatch(t+2,x,y,1,1,0);
                    activity.dispatchTouchEvent(move);
                }
                activity.dispatchTouchEvent(up);
            } finally { down.recycle(); move.recycle(); up.recycle(); }
            if (before.sameAs(capture(screen))!=(attempt==0))
                throw new AssertionError(attempt==0?"batched drag typed a key":"ordinary tap lost");
        }
    }
    private void tap(View screen,int x,int y) {
        int[] origin=new int[2];
        screen.getLocationInWindow(origin);
        long t=SystemClock.uptimeMillis();
        for (int action:new int[]{MotionEvent.ACTION_DOWN,MotionEvent.ACTION_UP}) {
            MotionEvent event=MotionEvent.obtain(t,SystemClock.uptimeMillis(),action,
                origin[0]+(x+0.5f)*screen.getWidth()/400,
                origin[1]+(y+0.5f)*screen.getHeight()/801,0);
            try {
                if (!activity.dispatchTouchEvent(event)) throw new AssertionError("tap "+x+","+y);
            } finally { event.recycle(); }
        }
    }
    private void expectText(View screen,String expected) throws ReflectiveOperationException {
        // Читаем только тестовую копию SheetText. Перед байтами идут length, edited, editing.
        java.lang.reflect.Field field=screen.getClass().getDeclaredField("state");
        field.setAccessible(true);
        java.nio.ByteBuffer state=((java.nio.ByteBuffer)field.get(screen)).asReadOnlyBuffer()
                                  .order(java.nio.ByteOrder.nativeOrder());
        byte[] text=expected.getBytes(java.nio.charset.StandardCharsets.UTF_8);
        for (int offset=12;offset+text.length<=state.capacity();offset+=4) {
            if (state.getInt(offset-12)!=text.length) continue;
            int i=0;
            while (i<text.length && state.get(offset+i)==text[i]) i++;
            if (i==text.length) return;
        }
        throw new AssertionError("unexpected SheetText, expected bytes="+text.length);
    }
    private Rect caret(View screen,Bitmap frame,int insertedLine) {
        ((Runnable)screen).run();
        Bitmap other=capture(screen);
        ((Runnable)screen).run();
        Rect bounds=new Rect();
        int w=frame.getWidth(),h=frame.getHeight()/2;
        int[] a=new int[w*h],b=new int[w*h];
        frame.getPixels(a,0,w,0,0,w,h);
        other.getPixels(b,0,w,0,0,w,h);
        for (int i=0;i<a.length;i++)
            if (a[i]!=b[i]) bounds.union(i%w,i/w,i%w+1,i/w+1);
        if (insertedLine>=0) {
            int gray=0;
            for (int y=6;y<36;y++) for (int x=0;x<10;x++) {
                int px=(insertedLine==0?16+x:356-x)*w/400;
                int py=(40*insertedLine+y)*frame.getHeight()/801;
                int i=py*w+px;
                if (a[i]==0xffaaaaaa && b[i]==a[i]) gray++;
            }
            if (gray<40) throw new AssertionError("deletion mark "+insertedLine+" pixels="+gray);
        }
        if (bounds.isEmpty()) throw new AssertionError("no blinking caret, height="+frame.getHeight());
        return bounds;
    }
    private void key(int action,int code,int modifiers) {
        long t=SystemClock.uptimeMillis();
        KeyEvent event=new KeyEvent(t,t,action,code,0,modifiers);
        event.setSource(InputDevice.SOURCE_KEYBOARD);
        if (!activity.dispatchKeyEvent(event)) throw new AssertionError("unhandled key "+code+"/"+action);
    }
    private void stroke(int code) {
        key(KeyEvent.ACTION_DOWN,code,0);
        key(KeyEvent.ACTION_UP,code,0);
    }
    private static final String first="Вода качнула облака,\n";
    private static final String rest="и на мгновение река\nстала глубокой вышиной.\nИ птица пролетела подо мной.";
    private View sheet() {
        ViewGroup content=activity.findViewById(android.R.id.content);
        return ((ViewGroup)content.getChildAt(0)).getChildAt(0);
    }
    // Системный путь выполняется вне главного потока и только в окне тестового APK.
    private void systemStroke(int code,String expected) {
        boolean[] focused={false};
        runOnMainSync(()->focused[0]=activity.hasWindowFocus() && sheet().isShown());
        if (!focused[0]) throw new AssertionError("test window inactive");
        sendKeyDownUpSync(code);
        waitForIdleSync();
        Throwable[] error={null};
        runOnMainSync(()->{
            try {
                if (!activity.hasWindowFocus()) throw new AssertionError("lost test window");
                expectText(sheet(),expected);
            } catch (Throwable t) { error[0]=t; }
        });
        if (error[0]!=null) throw new AssertionError("system key "+code+" "+error[0]);
    }
    private void checkKeyboard(View screen) throws ReflectiveOperationException {
        float density=screen.getResources().getDisplayMetrics().density;
        int l=screen.getLeft(),t=screen.getTop(),r=screen.getRight(),b=screen.getBottom();
        try {
            screen.layout(l,t,l+Math.round(400*density),t+Math.round(801*density));
            for (int line:new int[]{0,4}) {
                tap(screen,line==0?20:353,20+40*line);
                Bitmap before=capture(screen);
                Rect position=caret(screen,before,-1);
                tap(screen,78,728);
                if (!before.sameAs(capture(screen))) throw new AssertionError("key gap "+line);
                tap(screen,66,728);
                expectText(screen,line==0?"a"+first+rest:first+rest.replace("мной.","aмной."));
                Bitmap inserted=capture(screen);
                Rect typed=caret(screen,inserted,line);
                if (line==0 ? typed.left<=position.left : typed.right>=position.right)
                    throw new AssertionError("caret direction "+line);
                tap(screen,374,675);
                expectText(screen,first+rest);
                if (!position.equals(caret(screen,capture(screen),-1))) throw new AssertionError("caret after delete "+line);
                tap(screen,line==0?20:353,20+40*line);
                if (!before.sameAs(capture(screen))) throw new AssertionError("selection after delete "+line);
                stroke(KeyEvent.KEYCODE_A);
                if (!inserted.sameAs(capture(screen))) throw new AssertionError("hardware key "+line);
                stroke(KeyEvent.KEYCODE_DEL);
                expectText(screen,first+rest);
            }
            tap(screen,20,20);
            int[] bases={KeyEvent.KEYCODE_SEMICOLON,KeyEvent.KEYCODE_SLASH,
                         KeyEvent.KEYCODE_A,KeyEvent.KEYCODE_PERIOD,KeyEvent.KEYCODE_H,
                         KeyEvent.KEYCODE_Y,KeyEvent.KEYCODE_P,KeyEvent.KEYCODE_N,KeyEvent.KEYCODE_N,
                         KeyEvent.KEYCODE_Q,KeyEvent.KEYCODE_2,KeyEvent.KEYCODE_2,KeyEvent.KEYCODE_Y};
            int[] directions={KeyEvent.KEYCODE_COMMA,KeyEvent.KEYCODE_COMMA,
                              KeyEvent.KEYCODE_COMMA,KeyEvent.KEYCODE_COMMA,KeyEvent.KEYCODE_COMMA,
                              KeyEvent.KEYCODE_COMMA,KeyEvent.KEYCODE_COMMA,KeyEvent.KEYCODE_R,
                              KeyEvent.KEYCODE_PERIOD,KeyEvent.KEYCODE_O,KeyEvent.KEYCODE_R,
                              KeyEvent.KEYCODE_V,KeyEvent.KEYCODE_O};
            String[] options={"+","=","@","3","×","÷","−","ⁿ","ₙ","𐞥","²","₂","ʸ"};
            for (int i=0;i<bases.length;i++) {
                int base=bases[i];
                // Снимаем Shift до Meta. Физическая клавиша «/» остаётся зажатой.
                boolean shifted=base==KeyEvent.KEYCODE_SLASH;
                key(KeyEvent.ACTION_DOWN,base,shifted?KeyEvent.META_SHIFT_ON:0);
                if (shifted) expectText(screen,"?"+first+rest);
                key(KeyEvent.ACTION_DOWN,KeyEvent.KEYCODE_META_LEFT,KeyEvent.META_META_ON);
                key(KeyEvent.ACTION_DOWN,directions[i],KeyEvent.META_META_ON);
                try { expectText(screen,options[i]+first+rest); }
                catch (AssertionError error) { throw new AssertionError("chord "+base+"/"+directions[i],error); }
                key(KeyEvent.ACTION_UP,directions[i],KeyEvent.META_META_ON);
                key(KeyEvent.ACTION_UP,KeyEvent.KEYCODE_META_LEFT,0);
                key(KeyEvent.ACTION_UP,base,0);
                stroke(KeyEvent.KEYCODE_DEL);
                expectText(screen,first+rest);
            }
            key(KeyEvent.ACTION_DOWN,KeyEvent.KEYCODE_A,0);
            key(KeyEvent.ACTION_DOWN,KeyEvent.KEYCODE_META_RIGHT,KeyEvent.META_META_ON);
            key(KeyEvent.ACTION_DOWN,KeyEvent.KEYCODE_E,KeyEvent.META_META_ON);
            expectText(screen,"A"+first+rest);
            key(KeyEvent.ACTION_UP,KeyEvent.KEYCODE_E,KeyEvent.META_META_ON);
            key(KeyEvent.ACTION_UP,KeyEvent.KEYCODE_META_RIGHT,0);
            key(KeyEvent.ACTION_UP,KeyEvent.KEYCODE_A,0);
            stroke(KeyEvent.KEYCODE_DEL);
            expectText(screen,first+rest);
            key(KeyEvent.ACTION_DOWN,KeyEvent.KEYCODE_A,0);
            key(KeyEvent.ACTION_DOWN,KeyEvent.KEYCODE_META_RIGHT,KeyEvent.META_META_ON);
            screen.dispatchWindowFocusChanged(false);
            screen.dispatchWindowFocusChanged(true);
            stroke(KeyEvent.KEYCODE_E);
            expectText(screen,"ae"+first+rest);
            stroke(KeyEvent.KEYCODE_DEL);
            stroke(KeyEvent.KEYCODE_DEL);
            expectText(screen,first+rest);
            for (boolean cancel:new boolean[]{true,false}) {
                stroke(KeyEvent.KEYCODE_A);
                stroke(KeyEvent.KEYCODE_B);
                tap(screen,20,20);
                Bitmap origin=capture(screen);
                key(KeyEvent.ACTION_DOWN,KeyEvent.KEYCODE_META_RIGHT,KeyEvent.META_META_ON);
                key(KeyEvent.ACTION_DOWN,KeyEvent.KEYCODE_B,KeyEvent.META_META_ON);
                key(KeyEvent.ACTION_UP,KeyEvent.KEYCODE_B,KeyEvent.META_META_ON);
                expectText(screen,"ab"+first+rest);
                if (origin.sameAs(capture(screen))) throw new AssertionError("LEAP did not move");
                long now=SystemClock.uptimeMillis();
                KeyEvent up=new KeyEvent(now,now,KeyEvent.ACTION_UP,KeyEvent.KEYCODE_META_RIGHT,
                    0,0,-1,0,cancel?KeyEvent.FLAG_CANCELED:0,InputDevice.SOURCE_KEYBOARD);
                if (!activity.dispatchKeyEvent(up) || origin.sameAs(capture(screen))!=cancel)
                    throw new AssertionError("LEAP cancel="+cancel);
                stroke(KeyEvent.KEYCODE_DEL);
                expectText(screen,(cancel?"b":"a")+first+rest);
                tap(screen,20,20);
                stroke(KeyEvent.KEYCODE_DEL);
                expectText(screen,first+rest);
            }
            tap(screen,20,20);
            for (int i=0;i<8;i++) stroke(KeyEvent.KEYCODE_ENTER);
            expectText(screen,"\n".repeat(8)+first+rest);
            Rect lower=caret(screen,capture(screen),-1);
            if (lower.top<300*density) throw new AssertionError("cursor did not advance");
            screen.layout(l,t,l+Math.round(400*density),t+Math.round(481*density));
            Rect resized=caret(screen,capture(screen),-1);
            if (resized.height()!=lower.height()) throw new AssertionError("clipped cursor after resize");
            // Ручная прокрутка уводит каретку за нижний край. Размер сам её не возвращает.
            long down=SystemClock.uptimeMillis();
            for (int action:new int[]{MotionEvent.ACTION_DOWN,MotionEvent.ACTION_MOVE,MotionEvent.ACTION_UP}) {
                MotionEvent event=MotionEvent.obtain(down,SystemClock.uptimeMillis(),action,
                    80*density,(action==MotionEvent.ACTION_DOWN?30:190)*density,0);
                try { screen.dispatchTouchEvent(event); } finally { event.recycle(); }
            }
            for (int height:new int[]{481,521}) {
                screen.layout(l,t,l+Math.round(400*density),t+Math.round(height*density));
                Bitmap manual=capture(screen);
                ((Runnable)screen).run();
                if (!manual.sameAs(capture(screen))) throw new AssertionError("manual scroll lost "+height);
                ((Runnable)screen).run();
            }
            stroke(KeyEvent.KEYCODE_A);
            expectText(screen,"\n".repeat(8)+"a"+first+rest);
            caret(screen,capture(screen),-1);
            for (int i=0;i<9;i++) stroke(KeyEvent.KEYCODE_DEL);
            expectText(screen,first+rest);
        } finally { screen.layout(l,t,r,b); }
    }
    private void check() throws ReflectiveOperationException {
        window=activity.getWindow().getDecorView();
        Bitmap a=photo();
        View screen=sheet();
        pair(-0.3f);
        int right=screen.getRight();
        screen.layout(screen.getLeft(),screen.getTop(),right-32,screen.getBottom());
        screen.layout(screen.getLeft(),screen.getTop(),right,screen.getBottom());
        release(-0.3f,1);
        if (!a.sameAs(photo())) throw new AssertionError("resize committed a stale swipe");
        pair(-0.3f);
        screen.dispatchWindowFocusChanged(false);
        screen.dispatchWindowFocusChanged(true);
        if (!a.sameAs(photo())) throw new AssertionError("preview survived focus loss");
        release(-0.3f,0);
        if (!a.sameAs(photo())) throw new AssertionError("focus loss committed a stale swipe");
        pair(0);
        send(MotionEvent.ACTION_MOVE,2,0,-0.4f);
        Bitmap one=photo();
        if (one.sameAs(a)) throw new AssertionError("second pointer ignored");
        send(MotionEvent.ACTION_MOVE,2,-0.2f,-0.2f);
        if (!one.sameAs(photo())) throw new AssertionError("centroid");
        send(MotionEvent.ACTION_CANCEL,2,-0.2f);
        pair(-0.3f);
        Bitmap moving=photo();
        if (a.sameAs(moving)) throw new AssertionError("no preview");
        send(MotionEvent.ACTION_CANCEL,2,-0.3f);
        if (!a.sameAs(photo())) throw new AssertionError("cancel");
        // На границе адаптера имитируем потерю UP/CANCEL без автоотмены ViewGroup.
        pair(-0.3f);
        if (!moving.sameAs(photo())) throw new AssertionError("missing interrupted preview");
        long now=SystemClock.uptimeMillis();
        MotionEvent restart=MotionEvent.obtain(now,now,MotionEvent.ACTION_DOWN,
                screen.getWidth()/2f,screen.getHeight()/2f,0);
        try {
            if (!screen.dispatchTouchEvent(restart) || !a.sameAs(photo()))
                throw new AssertionError("new down kept interrupted preview");
        } finally { restart.recycle(); }
        send(MotionEvent.ACTION_CANCEL,2,-0.3f);
        pair(-0.3f);
        send(MotionEvent.ACTION_POINTER_UP | (1<<MotionEvent.ACTION_POINTER_INDEX_SHIFT),
             2,-0.3f,-0.3f,MotionEvent.FLAG_CANCELED);
        if (!a.sameAs(photo())) throw new AssertionError("cancelled pointer turned page");
        send(MotionEvent.ACTION_UP,1,-0.3f);
        if (!a.sameAs(photo())) throw new AssertionError("remaining pointer turned page");
        pair(-0.3f);
        release(-0.3f,1);
        Bitmap b=photo();
        if (b.sameAs(a) || b.sameAs(moving)) throw new AssertionError("no turn");
        pair(0.3f);
        release(0.3f,0);
        if (!a.sameAs(photo())) throw new AssertionError("return");
        Bitmap before=capture(screen);
        pair(-0.3f);
        send(MotionEvent.ACTION_POINTER_DOWN | (2<<MotionEvent.ACTION_POINTER_INDEX_SHIFT),3,-0.3f);
        if (!before.sameAs(capture(screen))) throw new AssertionError("third pointer kept preview");
        send(MotionEvent.ACTION_POINTER_UP | (2<<MotionEvent.ACTION_POINTER_INDEX_SHIFT),3,-0.3f);
        release(-0.3f,1);
        if (!before.sameAs(capture(screen))) throw new AssertionError("third pointer committed gesture");
        checkKeyboard(screen);
        checkBatch(screen);
    }
    @Override public void onStart() {
        Bundle result=new Bundle();
        try {
            activity=startActivitySync(new Intent().setClassName(getTargetContext(),"org.fum.fuma.Sheets")
                                      .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK));
            waitForIdleSync();
            systemStroke(KeyEvent.KEYCODE_A,"a"+first+rest);
            systemStroke(KeyEvent.KEYCODE_DPAD_LEFT,"a"+first+rest);
            systemStroke(KeyEvent.KEYCODE_B,"ba"+first+rest);
            systemStroke(KeyEvent.KEYCODE_DEL,"a"+first+rest);
            // Стрелка включает наведение. Backspace удаляет графему под меткой.
            systemStroke(KeyEvent.KEYCODE_DPAD_RIGHT,"a"+first+rest);
            systemStroke(KeyEvent.KEYCODE_B,"ab"+first+rest);
            systemStroke(KeyEvent.KEYCODE_DPAD_LEFT,"ab"+first+rest);
            systemStroke(KeyEvent.KEYCODE_DEL,"a"+first+rest);
            systemStroke(KeyEvent.KEYCODE_DPAD_LEFT,"a"+first+rest);
            systemStroke(KeyEvent.KEYCODE_DEL,first+rest);
            result.putString("systemKeys","PASS");
            runOnMainSync(()->{
                try { check(); result.putString("swipe","PASS"); }
                catch (Throwable t) { result.putString("failure",t.toString()); }
            });
        } catch (Throwable t) { result.putString("failure",t.toString()); }
        finish(result.containsKey("swipe")?Activity.RESULT_OK:Activity.RESULT_CANCELED,result);
    }
}
