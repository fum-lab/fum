# Две последовательные плоскости по w*h отсчётов. Начало строки не соседствует
# с концом предыдущей. Числа в последних двух столбцах учитывают квадрат 3×3.
function reject() { bad=1; exit 2 }
function near(mask,i,  x,y,dx,dy) {
    x=i%w; y=int(i/w)
    for (dy=-1;dy<=1;dy++) for (dx=-1;dx<=1;dx++)
        if (x+dx>=0 && x+dx<w && y+dy>=0 && y+dy<h && ((i+dy*w+dx) in mask)) return 1
    return 0
}
BEGIN {
    OFS="\t"
    if (w!~/^[1-9][0-9]*$/ || h!~/^[1-9][0-9]*$/ || hi<=lo || hi2<=lo2) reject()
    size=w*h
}
{
    for (j=1;j<=NF;j++) {
        if ($j!~/^[0-9]+$/ || n>=2*size) reject()
        v=$j+0
        if (n<size) {
            if (v<lo || v>hi) reject()
            if (v>lo) a[n+0]=(v-lo)*100/(hi-lo)
        } else {
            if (v<lo2 || v>hi2) reject()
            if (v>lo2) b[n-size]=(v-lo2)*100/(hi2-lo2)
        }
        n++
    }
}
END {
    if (bad || n!=2*size) exit 2
    for (t=25;t<=75;t+=25) {
        na=nb=both=farA=farB=0
        for (i in a) if (a[i]>=t) { left[i]=1; na++ }
        for (i in b) if (b[i]>=t) { right[i]=1; nb++ }
        for (i in left) {
            if (i in right) both++
            else if (!near(right,i)) farA++
        }
        for (i in right) if (!(i in left) && !near(left,i)) farB++
        print t,na,nb,both,na+nb-2*both,farA,farB
        for (i in left) delete left[i]
        for (i in right) delete right[i]
    }
}
