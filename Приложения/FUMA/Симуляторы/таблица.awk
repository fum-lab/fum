# System.map, unistd_64.h, syscall_table_64.h — из одной сборки ARM64.
FILENAME==ARGV[1] {sym[$3]=$2;next}
FILENAME==ARGV[2] && $1=="#define" && $2~/^__NR_/ {
    if($2=="__NR_syscalls") count=$3
    else {
        if($3 in names || $3 !~ /^[0-9]+$/) exit 1
        names[$3]=substr($2,6)
    }
}
FILENAME==ARGV[3] {
    if(!/^__SYSCALL(_WITH_COMPAT)?\([0-9]+, sys_[A-Za-z0-9_]+[,)]/) exit 1
    sub(/^[^(]*\(/,"");gsub(/[,)]/," ")
    if($1!=n++) exit 1
    name=($1 in names)?names[$1]:"-"
    symtype=sym["__arm64_"$2]
    if($2=="sys_ni_syscall") state=(name=="-"?"gap":"stub")
    else if(symtype=="W") state="weak"
    else if(symtype=="T" && name!="-") state="linked"
    else {print $0 > "/dev/stderr";exit 1}
    test=(name~/^get(pid|ppid|uid|euid|gid|egid)$/)
    if(test && state!="linked") exit 1
    print $1 "\t" name "\t" $2 "\t" state "\t" (test?"bound":"-")
}
END {if(!count || n!=count) exit 1}
