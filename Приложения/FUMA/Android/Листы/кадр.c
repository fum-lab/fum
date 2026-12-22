#include <jni.h>
#include "кадр-процесса.h"

JNIEXPORT jint JNICALL Java_org_fum_fuma_Sheets_size(JNIEnv *env,jclass type) {
    (void)env; (void)type;
    return sizeof(SheetView);
}
JNIEXPORT jboolean JNICALL Java_org_fum_fuma_Sheets_frame(JNIEnv *env,jclass type,
        jobject state,jint w,jint h,jint dx,jint dy,jobject buffer,jintArray pixels) {
    (void)type;
    if (w<2 || h<2 || w>2048 || h>2048 ||
        (*env)->GetDirectBufferCapacity(env,state)!=(jlong)sizeof(SheetView) ||
        (*env)->GetDirectBufferCapacity(env,buffer)!=3*w*h ||
        (*env)->GetArrayLength(env,pixels)!=w*h) return JNI_FALSE;
    SheetView *view=(*env)->GetDirectBufferAddress(env,state);
    unsigned char *rgb=(*env)->GetDirectBufferAddress(env,buffer);
    if (!view || !rgb) return JNI_FALSE;
    if (!view->gesture.values[1]) view->gesture=fum_sheet_start(0,3);
    if (!fum_frame(view,w,h,dx,dy,rgb)) return JNI_FALSE;
    jint *dst=(*env)->GetIntArrayElements(env,pixels,0);
    if (!dst) return JNI_FALSE;
    for (int i=0;i<w*h;i++,rgb+=3) dst[i]=0xff000000u|(rgb[0]<<16)|(rgb[1]<<8)|rgb[2];
    (*env)->ReleaseIntArrayElements(env,pixels,dst,0);
    return JNI_TRUE;
}
