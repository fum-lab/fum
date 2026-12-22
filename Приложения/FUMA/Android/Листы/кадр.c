#include <jni.h>
#include "кадр-процесса.h"
typedef struct { SheetView view; SheetContacts contacts; } Screen;

JNIEXPORT jint JNICALL Java_org_fum_fuma_Sheets_size(JNIEnv *env,jclass type) {
    (void)env; (void)type;
    return sizeof(Screen);
}
JNIEXPORT jint JNICALL Java_org_fum_fuma_Sheets_contact(JNIEnv *env,jclass type,
        jobject state,jint phase,jint count,jfloat x,jfloat y,jfloat x2,jfloat y2,
        jint w,jint h,jintArray output) {
    (void)type;
    if ((*env)->GetDirectBufferCapacity(env,state)!=(jlong)sizeof(Screen) ||
        (*env)->GetArrayLength(env,output)!=2) return -1;
    Screen *screen=(*env)->GetDirectBufferAddress(env,state);
    if (!screen) return -1;
    if (!(x>=-65536 && x<=65536 && y>=-65536 && y<=65536 &&
          x2>=-65536 && x2<=65536 && y2>=-65536 && y2<=65536)) {
        phase=3; x=y=x2=y2=0;
    }
    SheetInput input=sheet_contacts(&screen->contacts,phase,count,x*SHEET_UNIT,y*SHEET_UNIT,
                                    x2*SHEET_UNIT,y2*SHEET_UNIT,w,h);
    jint pair[]={input.x,input.y};
    (*env)->SetIntArrayRegion(env,output,0,2,pair);
    return input.action;
}
JNIEXPORT jboolean JNICALL Java_org_fum_fuma_Sheets_frame(JNIEnv *env,jclass type,
        jobject state,jint w,jint h,jint dx,jint dy,jobject buffer,jintArray pixels) {
    (void)type;
    if (w<2 || h<2 || w>2048 || h>2048 ||
        (*env)->GetDirectBufferCapacity(env,state)!=(jlong)sizeof(Screen) ||
        (*env)->GetDirectBufferCapacity(env,buffer)!=3*w*h ||
        (*env)->GetArrayLength(env,pixels)!=w*h) return JNI_FALSE;
    Screen *screen=(*env)->GetDirectBufferAddress(env,state);
    unsigned char *rgb=(*env)->GetDirectBufferAddress(env,buffer);
    if (!screen || !rgb) return JNI_FALSE;
    SheetView *view=&screen->view;
    if (!view->gesture.values[1]) view->gesture=fum_sheet_start(0,3);
    if (!fum_frame(view,w,h,dx,dy,rgb)) return JNI_FALSE;
    jint *dst=(*env)->GetIntArrayElements(env,pixels,0);
    if (!dst) return JNI_FALSE;
    for (int i=0;i<w*h;i++,rgb+=3) dst[i]=0xff000000u|(rgb[0]<<16)|(rgb[1]<<8)|rgb[2];
    (*env)->ReleaseIntArrayElements(env,pixels,dst,0);
    return JNI_TRUE;
}
