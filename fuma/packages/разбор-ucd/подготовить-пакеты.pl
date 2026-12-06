use strict;
use warnings;
use utf8;
use JSON::PP;

my ($file, $batch_size) = @ARGV;
die "expected a file and batch size 1..128\n"
    unless @ARGV == 2 && $batch_size =~ /\A[1-9][0-9]{0,2}\z/ && $batch_size <= 128;
open my $input, '<:raw', $file or die "$file: $!";
binmode STDOUT, ':raw';
my $json = JSON::PP->new->canonical->ascii;
my $offset = 0;
my @batch = (undef);
while (defined(my $line = <$input>)) {
    my $at = $offset;
    $offset += length $line;
    my $complete = $line =~ s/\n\z//;
    my @fields = split /;/, $line, -1;
    $fields[0] = [unpack 'C*', $fields[0] // ''];
    push @batch, {
        'смещение' => $at,
        'строка' => $complete && $line !~ /[^\x20-\x7e]/ ? JSON::PP::true : JSON::PP::false,
        'поля' => \@fields,
    };
    next unless @batch > $batch_size || eof($input);
    print $json->encode({
        'строки' => \@batch,
        'конец' => eof($input) ? JSON::PP::true : JSON::PP::false,
    }), "\n";
    @batch = ($batch[-1]);
}
