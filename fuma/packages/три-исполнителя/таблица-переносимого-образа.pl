use strict;
use warnings;
use utf8;
use JSON::PP qw(decode_json);

my $mutate = @ARGV == 1 && $ARGV[0] eq '--mutate';
die "unexpected arguments\n" if @ARGV && !$mutate;
binmode STDIN, ':raw';
local $/;
my $rows = decode_json(<STDIN>);
die "invalid fixture table\n" unless ref($rows) eq 'ARRAY' && @$rows >= 1 && @$rows <= 2047;
my $index = 0;
for my $row (@$rows) {
    my $input = $row->{"вход"};
    my $value = $row->{"ответ"};
    die "invalid fixture row\n" unless ref($input) eq 'ARRAY' && @$input == 3 &&
        !grep { !defined || !/\A-?[0-9]+\z/ } @$input;
    die "invalid expected value\n" if defined($value) && $value !~ /\A-?[0-9]+\z/;
    my $valid = defined($value) ? 1 : 0;
    $valid = 1 - $valid if $mutate && $index == 0;
    print ".quad ", join(",", @$input, $value // 0, $valid), "\n";
    ++$index;
}
