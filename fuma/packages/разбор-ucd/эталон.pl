use strict;
use warnings;
use JSON::PP;

my ($mode, $file) = @ARGV;
die "expected input, rows, full or intervals and a source file\n"
    unless @ARGV == 2 && $mode =~ /\A(?:input|rows|full|intervals)\z/;
open my $input, '<:raw', $file or die "$file: $!";
binmode STDOUT, ':raw';
my $json = JSON::PP->new->canonical->ascii;
my $category = qr/\A(?:L[ultmo]|M[nce]|N[dlo]|P[cdseifo]|S[mcko]|Z[slp]|C[cfson])\z/x;
my ($pending, $previous, $offset) = (undef, -1, 0);
while (defined(my $line = <$input>)) {
    my $at = $offset;
    $offset += length $line;
    die "line\@$at\n" unless $line =~ s/\n\z// && $line !~ /[^\x20-\x7e]/;
    my @field = split /;/, $line, -1;
    die "fields\@$at\n" unless @field == 15;
    my ($code, $name, $gc, $ccc, $bidi, $mirrored, $upper, $lower, $title) =
        @field[0, 1, 2, 3, 4, 9, 12, 13, 14];
    die "hex\@$at\n" unless $code =~ /\A[0-9A-F]{4,6}\z/;
    my $point = hex $code;
    die "order\@$at\n" unless $point > $previous && $point <= 0x10ffff;
    $previous = $point;
    die "category\@$at\n" unless $gc =~ $category;
    my $scalar = ($point < 0xd800 || $point > 0xdfff) ? $point : undef;
    die "surrogate\@$at\n" unless defined($scalar) == ($gc ne 'Cs');
    die "properties\@$at\n" unless $ccc =~ /\A(?:0|[1-9][0-9]{0,2})\z/ &&
        $ccc <= 255 && $bidi =~ /\A[A-Z]{1,3}\z/ && $mirrored =~ /\A[YN]\z/;
    for my $mapping ($upper, $lower, $title) {
        next unless length $mapping;
        die "mapping\@$at\n" unless $mapping =~ /\A[0-9A-F]{4,6}\z/;
        my $value = hex $mapping;
        die "mapping\@$at\n" if $value > 0x10ffff || ($value >= 0xd800 && $value <= 0xdfff);
    }

    my @properties = @field[2 .. 14];
    if ($pending) {
        my ($start, $label, $start_properties) = @$pending;
        die "range\@$at\n" unless $name eq "<$label, Last>" &&
            join(';', @properties) eq $start_properties;
        print $json->encode([$start, $point, $label, @properties]), "\n"
            if $mode eq 'intervals';
        $pending = undef;
    } elsif ($name =~ /\A<(.+), First>\z/) {
        $pending = [$point, $1, join(';', @properties), $at];
    } elsif ($name =~ /, Last>\z/) {
        die "range\@$at\n";
    } elsif ($mode eq 'intervals') {
        print $json->encode([$point, $point, $name, @properties]), "\n";
    }

    if ($mode eq 'input') {
        $field[3] = "$ccc";
        $field[0] = [unpack 'C*', $code];
        print $json->encode(\@field), "\n";
    } elsif ($mode eq 'full') {
        print $json->encode([$point, $scalar, [map { "$_" } @field]]), "\n";
    } elsif ($mode eq 'rows') {
        print $json->encode([$point, $scalar, "$name", "$gc", "$ccc", "$bidi", "$mirrored", "$upper", "$lower", "$title"]), "\n";
    }
}
die "range\@$pending->[3]\n" if $pending;
die "empty\@0\n" if $previous < 0;
