# Общая привязка Embedded Swift для ELF, включая частичную компоновку -r.
fuma_elf_link=("${FUMA_LLD:-$swift_bin/ld.lld}")
if [[ ${fuma_elf_link[0]##*/} == lld ]]; then
    fuma_elf_link+=(-flavor gnu)
fi
