use strict;
use warnings;
use Compress::Raw::Zlib qw(crc32);
use Digest::SHA qw(sha256_hex);
use FindBin qw($Bin);
use JSON::PP qw(decode_json);

sub read_bytes {
    my ($path) = @_;
    open my $stream, '<:raw', $path or die "$path: $!";
    local $/;
    return <$stream> // '';
}

sub write_bytes {
    my ($path, $bytes) = @_;
    open my $stream, '>:raw', $path or die "$path: $!";
    print {$stream} $bytes or die "$path: $!";
    close $stream or die "$path: $!";
}

my ($journal_path, $queries_path) = @ARGV;
die "expected journal and queries output paths\n" unless @ARGV == 2;
my $root = "$Bin/начальные-данные";
my $records = decode_json(read_bytes("$root/manifest.json"));
my $count = @$records;
die "invalid resource count\n" unless $count > 0;
my $directory = pack('a8 Q<', 'FUMJRN01', $count);
my $queries = ".LinitialQueryCount:\n    .quad $count\n.LinitialQueries:\n";
my $payload = '';
my %seen;
for my $record (@$records) {
    my ($file, $id, $release, $size, $sha) = @{$record}{qw(file id release bytes sha256)};
    die "invalid path\n" unless $file =~ m{\A(?:ucd|cldr)(?:/[a-zA-Z0-9_-]+(?:\.[a-zA-Z0-9_]+)?)+\z};
    die "invalid id: $file\n" unless $id =~ /\A[1-9][0-9]{0,8}\z/;
    my @version = split /\./, $release, -1;
    die "invalid release: $file\n" unless @version == 3 &&
        !grep { !/\A(?:0|[1-9][0-9]{0,2})\z/ || $_ > 255 } @version;
    my ($major, $minor, $patch) = @version;
    my $version = ($major << 16) | ($minor << 8) | $patch;
    die "duplicate key: $file\n" if $seen{"$id:$version"}++;
    my $path = "$root/$file";
    if ($record->{repositorySource}) {
        my $relative = "www.unicode.org/Public/$release/$file";
        die "invalid repository source: $file\n"
            unless $file =~ m{\Aucd/} && $record->{source} eq "https://$relative";
        $path = "$Bin/../../../../Источники/URL/https/$relative/response.body.txt";
    }
    my $bytes = read_bytes($path);
    die "source byte count or digest differs: $file\n"
        unless $size > 0 && length($bytes) == $size && sha256_hex($bytes) eq $sha;
    my $offset = 16 + 32 * $count + length($payload);
    $directory .= pack('Q<4', $id, $version, $offset, $size);
    $queries .= sprintf "    .quad %d, %d, %u, %u\n", $id, $version, $size, crc32($bytes);
    $payload .= $bytes;
}
write_bytes($journal_path, $directory . $payload);
write_bytes($queries_path, $queries);
