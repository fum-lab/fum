#!/bin/bash
set -euo pipefail

source_dir=$(cd "$(dirname "$0")" && pwd -P)
/usr/bin/perl -0777 -e '
    use strict;
    use warnings;
    my $include = shift;
    open my $shared, "<", $include or die "$include: $!\n";
    my $handler = <$shared> // "";
    $handler =~ s/^#include [^\n]*\n//mg;
    die "$include: empty handler\n" unless length $handler;

    my $duplicate = 0;
    for my $path (@ARGV) {
        open my $probe, "<", $path or die "$path: $!\n";
        my $source = <$probe> // "";
        next if index($source, $handler) < 0;
        print STDERR "$path\n";
        $duplicate = 1;
    }
    exit $duplicate;
' "$source_dir/завершение-пробы-el0.S.inc" "$source_dir"/проба-*.S
