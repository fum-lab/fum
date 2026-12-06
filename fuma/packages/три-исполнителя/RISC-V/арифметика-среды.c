#include <stdint.h>

// Swift передаёт числа по LP64, инструкции F и D выполняют операции в госте.
float __floatdisf(int64_t value) { return (float)value; }
float __floatundisf(uint64_t value) { return (float)value; }
double __floatdidf(int64_t value) { return (double)value; }
double __floatundidf(uint64_t value) { return (double)value; }
int64_t __fixdfdi(double value) { return (int64_t)value; }
float __addsf3(float a, float b) { return a + b; }
float __mulsf3(float a, float b) { return a * b; }
double __adddf3(double a, double b) { return a + b; }
double __muldf3(double a, double b) { return a * b; }
double __divdf3(double a, double b) { return a / b; }

int __unorddf2(double a, double b) { return a != a || b != b; }
int __eqdf2(double a, double b) { return a != b; }
int __ltdf2(double a, double b) {
    if (__unorddf2(a, b))
        return 1;
    return (a > b) - (a < b);
}
int __ledf2(double a, double b) { return __ltdf2(a, b); }
int __gtdf2(double a, double b) {
    if (__unorddf2(a, b))
        return -1;
    return (a > b) - (a < b);
}

double ceil(double value) {
    union { double value; uint64_t bits; } number = { .value = value };
    const uint64_t sign = UINT64_C(1) << 63;
    int exponent = (int)((number.bits >> 52) & 0x7ff) - 1023;
    if (exponent >= 52 || (number.bits & ~sign) == 0)
        return value;
    if (exponent < 0)
        return (number.bits & sign) ? -0.0 : 1.0;
    uint64_t fraction = (UINT64_C(1) << (52 - exponent)) - 1;
    if ((number.bits & fraction) == 0)
        return value;
    if ((number.bits & sign) == 0)
        number.bits += fraction;
    number.bits &= ~fraction;
    return number.value;
}
