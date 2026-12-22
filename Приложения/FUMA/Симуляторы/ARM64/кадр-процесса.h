#pragma once
#include "положение-листа.h"
// Буфер RGB размером ширина × высота × 3 принадлежит адаптеру.
int fum_frame(SheetView *, unsigned, unsigned, int, int, unsigned char *);
// Фазы 0–4 — начало, движение, отпускание, отмена, добавление контакта.
// При отпускании передаются координаты до исключения отпущенного контакта.
// Координаты в 1/256 пикселя кадра, без плавающей точки в госте.
enum { SHEET_UNIT=256 };
typedef struct { int x,y,count,moved; } SheetContacts;
// Действия 0–2 — пропуск, промежуточный кадр, итоговый кадр.
typedef struct { int action,x,y; } SheetInput;
SheetInput sheet_contacts(SheetContacts *,int,int,int,int,int,int,unsigned,unsigned);
