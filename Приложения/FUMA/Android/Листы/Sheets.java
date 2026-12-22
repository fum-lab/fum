package org.fum.fuma;

import android.app.Activity;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Rect;
import android.os.Bundle;
import android.view.MotionEvent;
import android.view.View;
import android.view.WindowInsets;
import java.nio.ByteBuffer;

public final class Sheets extends Activity {
    static { System.loadLibrary("sheets"); }
    private static native int size();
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
        root.addView(new Screen());
        setContentView(root);
    }

    private final class Screen extends View implements Runnable {
        final ByteBuffer state = ByteBuffer.allocateDirect(Sheets.size());
        final Rect bounds = new Rect();
        ByteBuffer rgb;
        int[] pixels;
        Bitmap visible, hidden;
        boolean alternate, tracking, pair;
        float sx, sy, startX, startY;
        Screen() { super(Sheets.this); }
        @Override protected void onSizeChanged(int w,int h,int oldW,int oldH) {
            tracking=false;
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
            if (!focus && tracking) cancelGesture();
            else restart();
        }
        void cancelGesture() {
            tracking=false;
            update(0,0);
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
            float x=event.getX()*sx, y=event.getY()*sy;
            if (event.getPointerCount()==2) {
                x=(x+event.getX(1)*sx)/2;
                y=(y+event.getY(1)*sy)/2;
            }
            switch (event.getActionMasked()) {
                case MotionEvent.ACTION_DOWN:
                    startX=x; startY=y; tracking=true; pair=false; break;
                case MotionEvent.ACTION_POINTER_DOWN:
                    if (tracking && event.getPointerCount()==2) {
                        startX=x; startY=y; pair=true;
                        update(0,0);
                        break;
                    }
                    // При третьем касании возвращаем исходный кадр.
                case MotionEvent.ACTION_CANCEL:
                    cancelGesture(); break;
                case MotionEvent.ACTION_MOVE:
                    if (tracking) {
                        removeCallbacks(this);
                        alternate=false;
                        drawFrame(visible,50000+Math.max(-2048,Math.min(2048,(int)(x-startX))),
                                  Math.max(-2048,Math.min(2048,(int)(y-startY))));
                        invalidate();
                    }
                    break;
                case MotionEvent.ACTION_POINTER_UP:
                case MotionEvent.ACTION_UP:
                    if (!tracking) break;
                    tracking=false;
                    // Android может отменить один контакт, оставив второй на экране.
                    if ((event.getFlags() & MotionEvent.FLAG_CANCELED)!=0) {
                        update(0,0);
                        break;
                    }
                    if (Math.abs(x-startX)<3 && Math.abs(y-startY)<3) {
                        if (!pair && x>=0 && y>=0 && x<visible.getWidth() && y<visible.getHeight())
                            update(32768+(int)x,32768+(int)y);
                        else update(0,0);
                    } else update((int)(x-startX),(int)(y-startY));
                    break;
            }
            return true;
        }
    }
}
