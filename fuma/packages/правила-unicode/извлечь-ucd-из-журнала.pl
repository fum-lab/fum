use strict;
use warnings;
use File::Basename qw(dirname);
use File::Path qw(make_path);
use Digest::SHA qw(sha256_hex);
use JSON::PP qw(decode_json);

sub read_bytes {
    my ($path) = @_;
    open my $stream, '<:raw', $path or die "$path: $!";
    local $/;
    return <$stream> // '';
}

my ($manifest_path, $journal_path, $output) = @ARGV;
die "expected manifest, journal and new output directory\n" unless @ARGV == 3 && !-e $output;
my $manifest = decode_json(read_bytes($manifest_path));
my @required = qw(UnicodeData.txt auxiliary/GraphemeBreakProperty.txt DerivedCoreProperties.txt
    emoji/emoji-data.txt DerivedNormalizationProps.txt);
my $ucd_version = 17 << 16;
my %manifest = map { $_->{file} => $_ } @$manifest;
my $journal = read_bytes($journal_path);
my ($magic, $count) = unpack('a8 Q<', $journal);
die "invalid journal header\n"
    unless defined($count) && $magic eq 'FUMJRN01' && $count <= int((length($journal)-16)/32);
my (%records, %sources);
my $end = 16 + $count * 32;
for my $index (0 .. $count - 1) {
    my ($id, $version, $offset, $length) = unpack('Q<4', substr($journal, 16 + 32 * $index, 32));
    die "invalid journal range or duplicate key\n"
        unless $offset == $end && $length > 0 && $length <= length($journal) - $offset
            && !exists $records{"$id:$version"};
    $records{"$id:$version"} = [$offset, $length];
    $end += $length;
}
die "unexpected journal tail\n" unless $end == length($journal);
for my $name (@required) {
    my $declaration = $manifest{"ucd/$name"} // die "missing declaration: $name\n";
    die "unexpected UCD release: $name\n" unless $declaration->{release} eq '17.0.0';
    my ($offset, $length) = @{$records{"$declaration->{id}:$ucd_version"}
        // die "missing journal version: $name\n"};
    my $bytes = substr($journal, $offset, $length);
    die "journal source digest differs: $name\n"
        unless $length == $declaration->{bytes} && sha256_hex($bytes) eq $declaration->{sha256};
    $sources{$name} = $bytes;
}
mkdir $output or die "$output: $!";
for my $name (@required) {
    my $path = "$output/$name";
    make_path(dirname($path));
    open my $stream, '>:raw', $path or die "$path: $!";
    print {$stream} $sources{$name} or die "$path: $!";
    close $stream or die "$path: $!";
}
