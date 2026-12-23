// Проверка структуры значения без исполнения проверяемой программы.
#define GT(s) text(s,sizeof(s)-1)
#define IS(x,s) ((x).kind==TEXT && same_text((x),GT(s)))
enum { G_BAD, G_VALUE, G_SET, G_RIGHT, G_SPENT };
typedef struct {
    Value names[193];
    int types[193];
    int64_t start[65], next[65], end[65];
    int base, composition;
} GraphScope;

static Value graph_field(Value obj, Value key) {
    if (obj.kind==OBJECT) for (unsigned i=0;i<obj.count;i++) {
        Value *pair = cells+obj.data+2*i;
        if (pair[0].kind==TEXT && same_text(pair[0],key)) return pair[1];
    }
    return (Value){0,0,INVALID};
}

static int graph_name(Value v) {
    if (v.kind!=TEXT || !v.count || v.count>128) return 0;
    const unsigned char *p=(const unsigned char *)(intptr_t)v.data;
    for (unsigned i=0;i<v.count;) {
        unsigned w=utf8_scalar_width(p+i,v.count-i);
        if (!w) return 0;
        int cp=p[i] & (w==1 ? 127u : 127u>>w);
        for (unsigned j=1;j<w;j++) cp=(cp<<6)|(p[i+j]&63);
        if (excluded_name_scalar(cp)) return 0;
        i+=w;
    }
    return 1;
}

static int graph_index(GraphScope *s, int n, Value name) {
    if (name.kind==TEXT) for (int i=0;i<n;i++)
        if (same_text(s->names[i],name)) return i;
    return -1;
}

static int graph_ref(GraphScope *s, int n, Value v) {
    if (v.kind!=ARRAY || v.count!=2 || !IS(cells[v.data],"переменная")) return -1;
    return graph_index(s,n,cells[v.data+1]);
}

static int graph_bind(GraphScope *s,int n,Value name,int type) {
    if (n>=193 || !graph_name(name) || graph_index(s,n,name)>=0) return 0;
    s->names[n]=name;
    s->types[n]=type;
    return 1;
}

// Глубина ограничена для стека загрузчика. Вложенные имена видны только в теле.
static int graph_expr(GraphScope *s, int n, Value v, int depth) {
    if (depth>64) return G_BAD;
    if (v.kind==INT || v.kind==TEXT) return G_VALUE;
    if (v.kind==OBJECT) {
        for (unsigned i=0;i<v.count;i++)
            if (graph_expr(s,n,cells[v.data+2*i+1],depth+1)!=G_VALUE) return G_BAD;
        return G_VALUE;
    }
    if (v.kind!=ARRAY || !v.count) return G_BAD;
    Value *a=cells+v.data, op=a[0];
    if (op.kind!=TEXT) return G_BAD;
    if (IS(op,"переменная")) {
        int i=graph_ref(s,n,v);
        return i>=0 && s->types[i]<=G_SET ? s->types[i] : G_BAD;
    }
    if (IS(op,"вызвать")) {
        if (!s->composition || v.count!=5 || !graph_name(a[1]) || !graph_name(a[2]) ||
            a[3].kind!=INT || a[3].data<1 || a[3].data>1000000) return G_BAD;
        return graph_expr(s,n,a[4],depth+1)==G_VALUE;
    }
    int mapSet=IS(op,"отобразить-множество-целых");
    if (mapSet || IS(op,"отобразить")) {
        if (v.count!=4 || (mapSet && !s->composition) ||
            graph_expr(s,n,a[1],depth+1)!=(mapSet ? G_SET : G_VALUE) ||
            !graph_bind(s,n,a[2],G_VALUE) || graph_expr(s,n+1,a[3],depth+1)!=G_VALUE) return G_BAD;
        return mapSet ? G_SET : G_VALUE;
    }
    int fold=IS(op,"обойти-множество-целых");
    if (fold || IS(op,"упорядочить-множество-целых")) {
        if (!s->composition || v.count!=(fold ? 7u : 3u) ||
            !IS(a[2],"модуль-целого-затем-целое@1") || graph_expr(s,n,a[1],depth+1)!=G_SET) return G_BAD;
        if (fold && (graph_expr(s,n,a[3],depth+1)!=G_VALUE ||
            !graph_bind(s,n,a[4],G_VALUE) || !graph_bind(s,n+1,a[5],G_VALUE) ||
            graph_expr(s,n+2,a[6],depth+1)!=G_VALUE)) return G_BAD;
        return G_VALUE;
    }
    if (!graph_arity(op,v.count-1)) return G_BAD;
    for (unsigned i=1;i<v.count;i++)
        if (graph_expr(s,n,a[i],depth+1)!=G_VALUE) return G_BAD;
    return IS(op,"множество-целых") ? (s->composition ? G_SET : G_BAD) : G_VALUE;
}

static int graph_step(GraphScope *s, int n, Value v, int result) {
    if (!s->composition || v.kind!=ARRAY || !v.count) return graph_expr(s,n,v,0);
    Value *a=cells+v.data;
    if (!result && IS(a[0],"область-записи")) {
        if ((v.count!=3 && v.count!=4) || a[1].kind!=INT || a[2].kind!=INT ||
            a[1].data<0 || a[2].data<=0 || a[1].data>INT64_MAX-a[2].data) return G_BAD;
        int base=v.count==4 ? graph_ref(s,n,a[3]) : -1;
        if (v.count==4 && (base<0 || s->types[base]!=G_VALUE)) return G_BAD;
        if (s->base!=-2 && s->base!=base) return G_BAD;
        s->base=base;
        int64_t start=a[1].data,end=start+a[2].data;
        for (int i=1;i<n;i++) if (s->types[i]>=G_RIGHT &&
            start<s->end[i] && end>s->start[i]) return G_BAD;
        s->start[n]=s->next[n]=start;
        s->end[n]=end;
        return G_RIGHT;
    }
    int publish=IS(a[0],"опубликовать-область");
    if (publish || (!result && IS(a[0],"дописать-байты"))) {
        int i=v.count>=2 ? graph_ref(s,n,a[1]) : -1;
        if (i<0 || s->types[i]!=G_RIGHT) return G_BAD;
        s->types[i]=G_SPENT;
        if (publish) return v.count==2 && s->next[i]==s->end[i];
        if (v.count<4 || v.count>67 || a[2].kind!=INT || a[2].data!=s->next[i] ||
            s->end[i]-s->next[i]<v.count-3) return G_BAD;
        for (unsigned j=3;j<v.count;j++)
            if ((a[j].kind==INT && (a[j].data<0 || a[j].data>255)) ||
                graph_expr(s,n,a[j],1)!=G_VALUE) return G_BAD;
        s->start[n]=s->start[i];
        s->next[n]=s->next[i]+(v.count-3);
        s->end[n]=s->end[i];
        return G_RIGHT;
    }
    return graph_expr(s,n,v,0);
}

static int valid_graph(Value v) {
    if (v.kind!=OBJECT || v.count!=4) return 0;
    GraphScope scope;
    Value schema=graph_field(v,GT("схема")), numbers=graph_field(v,GT("числа"));
    Value vars=graph_field(v,GT("переменные"));
    scope.composition=IS(schema,"fuma.граф-JSON.2");
    if ((!scope.composition && !IS(schema,"fuma.граф-JSON.1")) ||
        !IS(numbers,"целые64-без-дробей") || vars.kind!=ARRAY || vars.count>64) return 0;
    scope.base=-2;
    scope.names[0]=GT("вход");
    scope.types[0]=G_VALUE;
    int n=1;
    for (unsigned i=0;i<vars.count;i++,n++) {
        Value item=cells[vars.data+i];
        if (item.kind!=OBJECT || item.count!=2) return 0;
        int type=graph_step(&scope,n,graph_field(item,GT("значение")),0);
        if (!type || !graph_bind(&scope,n,graph_field(item,GT("имя")),type)) return 0;
    }
    if (graph_step(&scope,n,graph_field(v,GT("результат")),1)!=G_VALUE) return 0;
    for (int i=1;i<n;i++) if (scope.types[i]==G_RIGHT) return 0;
    return 1;
}
#undef GT
#undef IS
