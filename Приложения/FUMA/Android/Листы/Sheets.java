package org.fum.fuma;

import android.app.Activity;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Rect;
import android.os.Bundle;
import android.view.KeyEvent;
import android.view.InputDevice;
import android.view.MotionEvent;
import android.view.View;
import android.view.WindowInsets;
import java.nio.ByteBuffer;

public final class Sheets extends Activity {
    static { System.loadLibrary("sheets"); }
    private static native int size();
    private static native int contact(ByteBuffer state,int phase,int count,float x,float y,
                                      float x2,float y2,int w,int h,int[] output);
    private static native boolean frame(ByteBuffer state, int w, int h, int dx, int dy,
                                        ByteBuffer buffer, int[] pixels);
    @Override public void onCreate(Bundle saved) {
        super.onCreate(saved);
        android.widget.FrameLayout root = new android.widget.FrameLayout(this);
        root.setOnApplyWindowInsetsListener((v, insets) -> {
            android.graphics.Insets a = insets.getInsets(WindowInsets.Type.systemBars() |
                                                        WindowInsets.Type.displayCutout());
            v.setPadding(a.left,a.top,a.right,a.bottom);
            return insets;
        });
        screen=new Screen();
        root.addView(screen);
        setContentView(root);
    }

    private Screen screen;
    // Тот же пакет HID, что у окна Apple VM. Аккорды и поиск обрабатывает FUMOS.
    @Override public boolean dispatchKeyEvent(KeyEvent event) {
        int action=event.getAction();
        if (screen==null || screen.visible==null || !event.isFromSource(InputDevice.SOURCE_KEYBOARD) ||
            (action!=KeyEvent.ACTION_DOWN && action!=KeyEvent.ACTION_UP))
            return super.dispatchKeyEvent(event);
        int code=event.getKeyCode();
        int hid;
        if (code>=KeyEvent.KEYCODE_A && code<=KeyEvent.KEYCODE_Z)
            hid=4+code-KeyEvent.KEYCODE_A;
        else if (code>=KeyEvent.KEYCODE_0 && code<=KeyEvent.KEYCODE_9)
            hid=code==KeyEvent.KEYCODE_0?39:30+code-KeyEvent.KEYCODE_1;
        else switch (code) {
            case KeyEvent.KEYCODE_ENTER: hid=40; break;
            case KeyEvent.KEYCODE_ESCAPE: hid=41; break;
            case KeyEvent.KEYCODE_DEL: hid=42; break;
            case KeyEvent.KEYCODE_SPACE: hid=44; break;
            case KeyEvent.KEYCODE_MINUS: hid=45; break;
            case KeyEvent.KEYCODE_EQUALS: hid=46; break;
            case KeyEvent.KEYCODE_LEFT_BRACKET: hid=47; break;
            case KeyEvent.KEYCODE_RIGHT_BRACKET: hid=48; break;
            case KeyEvent.KEYCODE_BACKSLASH: hid=49; break;
            case KeyEvent.KEYCODE_SEMICOLON: hid=51; break;
            case KeyEvent.KEYCODE_APOSTROPHE: hid=52; break;
            case KeyEvent.KEYCODE_GRAVE: hid=53; break;
            case KeyEvent.KEYCODE_COMMA: hid=54; break;
            case KeyEvent.KEYCODE_PERIOD: hid=55; break;
            case KeyEvent.KEYCODE_SLASH: hid=56; break;
            case KeyEvent.KEYCODE_DPAD_RIGHT: hid=79; break;
            case KeyEvent.KEYCODE_DPAD_LEFT: hid=80; break;
            case KeyEvent.KEYCODE_NUMPAD_ENTER: hid=88; break;
            case KeyEvent.KEYCODE_META_LEFT: hid=227; break;
            case KeyEvent.KEYCODE_META_RIGHT: hid=231; break;
            default:
                if (!event.isPrintingKey()) return super.dispatchKeyEvent(event);
                hid=255;
        }
        // Отмена прерывает ввод так же, как потеря фокуса.
        if (event.isCanceled()) {
            screen.update(35000,0);
            return true;
        }
        int flags=(event.isShiftPressed()?1:0)|(event.isCtrlPressed()?2:0)|
                  (event.isAltPressed()?4:0)|(event.isMetaPressed()?8:0);
        int cp=event.getUnicodeChar(event.getMetaState() & ~(KeyEvent.META_META_MASK|KeyEvent.META_CTRL_MASK));
        screen.update(35000+hid+256*flags+(action==KeyEvent.ACTION_UP?4096:0),cp);
        return true;
    }

    private final class Screen extends View implements Runnable {
        final ByteBuffer state = ByteBuffer.allocateDirect(Sheets.size());
        final Rect bounds = new Rect();
        ByteBuffer rgb;
        int[] pixels;
        Bitmap visible, hidden;
        final int[] input=new int[2];
        boolean alternate;
        float sx, sy;
        Screen() { super(Sheets.this); }
        @Override protected void onSizeChanged(int w,int h,int oldW,int oldH) {
            contact(state,3,0,0,0,0,0,0,0,input);
            if (w<2 || h<2) return;
            float scale = Math.max(getResources().getDisplayMetrics().density, Math.max(w,h)/2048f);
            int x = Math.max(2,Math.round(w/scale)), y = Math.max(2,Math.round(h/scale));
            bounds.set(0,0,w,h);
            sx=(float)x/w; sy=(float)y/h;
            pixels=new int[x*y]; rgb=ByteBuffer.allocateDirect(x*y*3);
            visible=Bitmap.createBitmap(x,y,Bitmap.Config.ARGB_8888);
            hidden=Bitmap.createBitmap(x,y,Bitmap.Config.ARGB_8888);
            update(0,0);
        }
        void drawFrame(Bitmap image,int x,int y) {
            int w=image.getWidth(), h=image.getHeight();
            if (!frame(state,w,h,x,y,rgb,pixels)) throw new IllegalStateException("FUMOS");
            image.setPixels(pixels,0,w,0,0,w,h);
        }
        void update(int x,int y) {
            drawFrame(visible,x,y);
            drawFrame(hidden,34816,34816);
            restart();
        }
        void restart() {
            removeCallbacks(this);
            alternate=false;
            invalidate();
            if (hasWindowFocus()) postDelayed(this,500);
        }
        @Override public void run() {
            if (!hasWindowFocus()) return;
            alternate=!alternate;
            invalidate();
            postDelayed(this,500);
        }
        @Override public void onWindowFocusChanged(boolean focus) {
            super.onWindowFocusChanged(focus);
            if (!focus && visible!=null) {
                contact(state,3,0,0,0,0,0,0,0,input);
                update(35000,0);
            }
            else restart();
        }
        @Override protected void onDetachedFromWindow() {
            removeCallbacks(this);
            super.onDetachedFromWindow();
        }
        @Override protected void onDraw(Canvas canvas) {
            if (visible!=null) canvas.drawBitmap(alternate?hidden:visible,null,bounds,null);
        }
        @Override public boolean onTouchEvent(MotionEvent event) {
            if (visible==null) return true;
            int phase;
            switch (event.getActionMasked()) {
                case MotionEvent.ACTION_DOWN: phase=0; break;
                case MotionEvent.ACTION_MOVE: phase=1; break;
                case MotionEvent.ACTION_POINTER_UP:
                case MotionEvent.ACTION_UP:
                    phase=(event.getFlags() & MotionEvent.FLAG_CANCELED)==0?2:3; break;
                case MotionEvent.ACTION_CANCEL: phase=3; break;
                case MotionEvent.ACTION_POINTER_DOWN: phase=4; break;
                default: return true;
            }
            int count=event.getPointerCount();
            // Передаём всю траекторию в FUMOS, рисуем только последний кадр пакета.
            if (phase==1 || phase==2) {
                for (int i=0;i<event.getHistorySize();i++) {
                    int step=contact(state,1,count,event.getHistoricalX(0,i)*sx,
                                     event.getHistoricalY(0,i)*sy,
                                     count>1?event.getHistoricalX(1,i)*sx:0,
                                     count>1?event.getHistoricalY(1,i)*sy:0,
                                     visible.getWidth(),visible.getHeight(),input);
                    if (step<0) throw new IllegalStateException("FUMOS contact history");
                    if (step==2) { update(input[0],input[1]); return true; }
                }
            }
            int action=contact(state,phase,count,event.getX()*sx,event.getY()*sy,
                               count>1?event.getX(1)*sx:0,count>1?event.getY(1)*sy:0,
                               visible.getWidth(),visible.getHeight(),input);
            if (action==1) {
                removeCallbacks(this);
                alternate=false;
                drawFrame(visible,input[0],input[1]);
                invalidate();
            } else if (action==2) update(input[0],input[1]);
            else if (action!=0) throw new IllegalStateException("FUMOS contact");
            return true;
        }
    }
}
