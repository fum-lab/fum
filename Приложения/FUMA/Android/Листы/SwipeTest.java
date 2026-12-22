package org.fum.fuma;

import android.app.Activity;
import android.app.Instrumentation;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.os.Bundle;
import android.os.SystemClock;
import android.view.InputDevice;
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
    private void check() {
        window=activity.getWindow().getDecorView();
        Bitmap a=photo();
        ViewGroup content=activity.findViewById(android.R.id.content);
        View screen=((ViewGroup)content.getChildAt(0)).getChildAt(0);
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
        checkBatch(screen);
    }
    @Override public void onStart() {
        Bundle result=new Bundle();
        try {
            activity=startActivitySync(new Intent().setClassName(getTargetContext(),"org.fum.fuma.Sheets")
                                      .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK));
            waitForIdleSync();
            runOnMainSync(()->{
                try { check(); result.putString("swipe","PASS"); }
                catch (Throwable t) { result.putString("failure",t.toString()); }
            });
        } catch (Throwable t) { result.putString("failure",t.toString()); }
        finish(result.containsKey("swipe")?Activity.RESULT_OK:Activity.RESULT_CANCELED,result);
    }
}
