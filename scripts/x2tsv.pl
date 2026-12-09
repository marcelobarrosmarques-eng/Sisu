#!/usr/bin/perl
# usage: x2tsv.pl <extracted_dir> <sheetN> > out.tsv
use strict; use warnings;
my ($d, $sh) = @ARGV;
binmode STDOUT, ':raw';
my @ss;
if (open my $fh, '<:raw', "$d/xl/sharedStrings.xml") {
  local $/; my $x = <$fh>;
  while ($x =~ m{<si>(.*?)</si>}gs) {
    my $si = $1; my $t = '';
    while ($si =~ m{<t[^>]*>(.*?)</t>}gs) { $t .= $1 }
    $t =~ s/&lt;/</g; $t =~ s/&gt;/>/g; $t =~ s/&quot;/"/g; $t =~ s/&apos;/'/g; $t =~ s/&amp;/&/g;
    $t =~ s/[\t\r\n]+/ /g;
    push @ss, $t;
  }
}
open my $fh, '<:raw', "$d/xl/worksheets/$sh.xml" or die;
local $/; my $x = <$fh>;
sub colnum { my $c = shift; my $n = 0; $n = $n*26 + ord($_)-64 for split //, $c; $n }
while ($x =~ m{<row[^>]*?(?:/>|>(.*?)</row>)}gs) {
  my $r = $1 // ''; my @v;
  while ($r =~ m{<c r="([A-Z]+)\d+"([^>]*?)(?:/>|>(.*?)</c>)}gs) {
    my ($col, $attr, $in) = ($1, $2, $3 // '');
    my $val = '';
    if ($in =~ m{<v>(.*?)</v>}s) { $val = $1 }
    elsif ($in =~ m{<is>.*?<t[^>]*>(.*?)</t>}s) { $val = $1 }
    $val = $ss[$val] if $attr =~ /t="s"/ && $val ne '';
    $val =~ s/[\t\r\n]+/ /g;
    $v[colnum($col)-1] = $val;
  }
  print join("\t", map { $_ // '' } @v), "\n";
}
