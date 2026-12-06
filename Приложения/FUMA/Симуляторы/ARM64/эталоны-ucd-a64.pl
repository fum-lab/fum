use utf8;
use strict;
use warnings;
use JSON::PP;

die "expected source, host rows and intervals, output files, optional host errors\n"
    unless @ARGV == 6 || @ARGV == 7;
open my $source, '<:raw', $ARGV[0] or die "$ARGV[0]: $!";
open my $rows, '<:raw', $ARGV[1] or die "$ARGV[1]: $!";
open my $intervals, '<:raw', $ARGV[2] or die "$ARGV[2]: $!";
open my $row_out, '>:raw', $ARGV[3] or die "$ARGV[3]: $!";
open my $interval_out, '>:raw', $ARGV[4] or die "$ARGV[4]: $!";

my $json = JSON::PP->new->ascii;

sub packed_fields {
    my (@fields) = @_;
    for my $field (@fields) {
        die "invalid fixture field" unless defined($field) && length($field) <= 65535 && $field !~ /[^\x20-\x7e]/;
    }
    return join '', map { pack('v', length($_)) . $_ } @fields;
}

my $offset = 0;
my $row_count = 0;
while (defined(my $line = <$source>)) {
    my $length = length($line);
    die "missing LF at $offset" unless $line =~ s/\n\z//;
    my @fields = split /;/, $line, -1;
    die "wrong field count at $offset" unless @fields == 15;
    my $row = $json->decode(scalar(<$rows>) // die "missing oracle row");
    die "wrong oracle shape" unless @$row == 10;
    print {$row_out} pack('V3', $offset, $row->[0], $row->[1] // 0xffffffff),
        packed_fields(@fields, @$row[2 .. 9]);
    $offset += $length;
    ++$row_count;
}
die "extra oracle row" if defined(<$rows>);
die "wrong source dimensions" unless $row_count == 40575 && $offset == 2198209;

my $interval_count = 0;
while (defined(my $line = <$intervals>)) {
    my $row = $json->decode($line);
    die "wrong interval shape" unless @$row == 16;
    print {$interval_out} pack('V2', @$row[0, 1]), packed_fields(@$row[2 .. 15]);
    ++$interval_count;
}
die "wrong interval count" unless $interval_count == 40555;
close $row_out or die "rows output: $!";
close $interval_out or die "intervals output: $!";

open my $error_out, '>:raw', $ARGV[5] or die "$ARGV[5]: $!";
if (@ARGV == 7) {
    open my $error_source, '<:raw', $ARGV[6] or die "$ARGV[6]: $!";
    local $/;
    my $errors = JSON::PP->new->utf8->decode(<$error_source>);
    my %code = (line => 1, fields => 2, hex => 3, order => 4, category => 5, range => 6);
    for my $fixture (@$errors) {
        my $bytes = join '', map { "$_\n" } @{ $fixture->{"строки"} };
        my $expected = $fixture->{"ожидание"};
        my $reason = $code{ $expected->{"отказ"} } // die "unknown error fixture";
        my $offset = $expected->{"смещение"};
        die "invalid error position" unless defined($offset) && $offset =~ /\A[0-9]+\z/ && $offset < length($bytes);
        print {$error_out} pack('V3', length($bytes), $reason, $offset), $bytes;
    }
}
close $error_out or die "errors output: $!";
