use strict;
use warnings;
use JSON::PP;

my ($dir) = @ARGV;
die "expected a checked source directory\n" unless @ARGV == 1;
my %tables;
my %exclusions;

sub selected {
    my ($table, $property, $argument) = @_;
    return $property if $table eq 'GCB';
    return $argument if $table eq 'InCB' && $property eq 'InCB';
    return 1 if $table eq 'ExtPict' && $property eq 'Extended_Pictographic';
    return 1 if $table eq 'FCE' && $property eq 'Full_Composition_Exclusion';
    return undef;
}

for my $source (
    ['GCB','auxiliary/GraphemeBreakProperty.txt'],
    ['InCB','DerivedCoreProperties.txt'],
    ['ExtPict','emoji/emoji-data.txt'],
    ['FCE','DerivedNormalizationProps.txt'],
) {
    my ($table, $name) = @$source;
    open my $stream, '<:raw', "$dir/$name" or die "$name: $!";
    while (my $line = <$stream>) {
        next unless $line =~ /^([0-9A-F]+)(?:\.\.([0-9A-F]+))?\s*;\s*(\w+)(?:\s*;\s*(\w+))?/;
        my ($first, $last, $property, $argument) = ($1, $2, $3, $4);
        my $value = selected($table, $property, $argument);
        next unless defined $value;
        my ($lo, $hi) = (hex($first), hex($last // $first));
        die "$name: inverted interval" if $hi < $lo;
        push @{$tables{$table}}, [$lo, $hi, $value];
        if ($table eq 'FCE') {
            $exclusions{$_} = 1 for $lo .. $hi;
        }
    }
}

open my $data, '<:raw', "$dir/UnicodeData.txt" or die "UnicodeData.txt: $!";
my (@decomposition, @composition, $first);
while (my $line = <$data>) {
    chomp $line;
    my @fields = split /;/, $line, -1;
    die "field count" unless @fields == 15;
    my ($source, $name, $ccc, $mapping) = @fields[0, 1, 3, 5];
    my $point = hex $source;
    if ($name =~ /, First>$/) {
        die "nested range" if defined $first;
        $first = $point;
    } elsif ($name =~ /, Last>$/) {
        die "missing range beginning" unless defined $first;
        push @{$tables{CCC}}, [$first, $point, 0 + $ccc] if $ccc;
        $first = undef;
    } else {
        die "unclosed range" if defined $first;
        push @{$tables{CCC}}, [$point, $point, 0 + $ccc] if $ccc;
    }
    next unless length $mapping;
    my $tag = $mapping =~ s/^<([A-Za-z]+)>\s+// ? $1 : undef;
    die "mapping" unless $mapping =~ /^[0-9A-F]+(?: [0-9A-F]+)*$/;
    my @scalars = map { hex $_ } split / /, $mapping;
    push @decomposition, [$point, $tag, \@scalars];
    push @composition, [$scalars[0], $scalars[1], $point]
        if !defined($tag) && @scalars == 2 && !$exclusions{$point};
}
die "unclosed range" if defined $first;

sub interval_order {
    return $a->[0] <=> $b->[0] || $a->[1] <=> $b->[1];
}
for my $table (keys %tables) {
    my @compact;
    for my $interval (sort interval_order @{$tables{$table}}) {
        my $previous = $compact[-1];
        die "$table: overlapping intervals" if $previous && $previous->[1] >= $interval->[0];
        if ($previous && $previous->[1] + 1 == $interval->[0] && $previous->[2] eq $interval->[2]) {
            $previous->[1] = $interval->[1];
        } else {
            push @compact, $interval;
        }
    }
    $tables{$table} = \@compact;
}
@composition = sort interval_order @composition;
print JSON::PP->new->canonical->ascii->encode({
    schema => 'fum.unicode.tables.1',
    ucd => '17.0.0',
    ranges => \%tables,
    decomposition => \@decomposition,
    composition => \@composition,
}), "\n";
