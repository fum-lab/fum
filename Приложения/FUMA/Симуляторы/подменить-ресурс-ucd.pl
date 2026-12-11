use strict;
use warnings;

my ($path) = @ARGV;
open my $file, '+<:raw', $path or die "$path: $!";
local $/;
my $journal = <$file>;
die "invalid journal\n" unless length($journal) >= 16 && substr($journal, 0, 8) eq 'FUMJRN01';
my $count = unpack('Q<', substr($journal, 8, 8));
die "invalid record table\n" if $count > int((length($journal) - 16) / 32);
my @records = grep { unpack('Q<', substr($journal, 16 + 32 * $_, 8)) == 9 } 0 .. $count - 1;
die "expected one GCB resource\n" unless @records == 1;
my $offset = unpack('Q<', substr($journal, 32 + 32 * $records[0], 8));
die "invalid GCB offset\n" if $offset < 16 + 32 * $count || $offset >= length($journal);
seek($file, $offset, 0) or die "$path: $!";
print {$file} substr($journal, $offset, 1) ^ "\x01" or die "$path: $!";
close $file or die "$path: $!";
