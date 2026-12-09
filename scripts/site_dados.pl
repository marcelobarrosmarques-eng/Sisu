#!/usr/bin/perl
# usage: site_dados.pl <consolidado.csv> <saida_dir>
# Gera ofertas.json: uma oferta = curso (CO_IES_CURSO) + turno (+ campus se EaD).
# Modalidade 0 = ampla concorrência, série 2021..2025 (5 posições).
# Demais modalidades = subtipos da Lei de Cotas, série 2024..2025 (2 posições).
# Cada posição: [vagas, nota_de_corte|null, inscricoes] ou 0 (não ofertada).
use strict; use warnings;
use Text::ParseWords qw(parse_line);
my ($in, $dir) = @ARGV;
open my $fh, '<:raw', $in or die;
my $h = <$fh>; $h =~ s/^\xEF\xBB\xBF//; $h =~ s/\r?\n$//; my @h = split /;/, $h;
my @mods = qw(AC LB_PPI LI_PPI LB_PP LI_PP LB_I LI_I LB_Q LI_Q LB_PCD LI_PCD LB_EP LI_EP);
my %modi; @modi{@mods} = 0..$#mods;
my (%idx, %lists);
sub ix { my ($t, $v) = @_; $idx{$t}{$v} //= do { push @{$lists{$t}}, $v; $#{$lists{$t}} } }
my (%of, @ordem, $dups);
while (my $l = <$fh>) {
  $l =~ s/\r?\n$//;
  my @v = $l =~ /"/ ? parse_line(';', 0, $l) : split(/;/, $l, -1);
  my %r; @r{@h} = @v;
  my $ano = $r{ANO}; my $tp = $r{TP_MOD_CONCORRENCIA};
  my $mod;
  if ($tp eq 'A') { $mod = 'AC' } elsif ($tp eq 'L' && $ano >= 2024) { $mod = $r{TIPO_CONCORRENCIA} } else { next }
  next unless exists $modi{$mod};
  my $k = "$r{CO_IES_CURSO}|$r{DS_TURNO}"; $k .= "|$r{NO_CAMPUS}" if $r{DS_TURNO} eq 'EaD';
  my $o = $of{$k} //= do { push @ordem, $k; { s => {} } };
  if (!$o->{ano} || $ano >= $o->{ano}) {
    $o->{ano} = $ano;
    $o->{a} = [ ix('ies', join("\t", @r{qw(SG_IES NO_IES DS_CATEGORIA_ADM DS_ORGANIZACAO_ACADEMICA)})),
                ix('cursos', $r{NO_CURSO}),
                ix('mun', join("\t", @r{qw(NO_MUNICIPIO_CAMPUS SG_UF_CAMPUS DS_REGIAO_CAMPUS)})),
                ix('campus', $r{NO_CAMPUS}), ix('graus', $r{DS_GRAU}), ix('turnos', $r{DS_TURNO}) ];
  }
  my $mi = $modi{$mod};
  my $pos = $mi == 0 ? $ano - 2021 : $ano - 2024;
  my $s = $o->{s}{$mi} //= [ (0) x ($mi == 0 ? 5 : 2) ];
  if ($s->[$pos]) { $dups++; next }
  my $nota = $r{NU_NOTACORTE}; $nota =~ s/,/./;
  $s->[$pos] = [ ($r{QT_VAGAS} eq '' ? 0 : $r{QT_VAGAS}) + 0, $nota eq '' ? 'null' : $nota + 0, $r{QT_INSCRICAO} + 0 ];
}
sub js { my $s = shift; $s =~ s/\\/\\\\/g; $s =~ s/"/\\"/g; qq("$s") }
sub arr { my $x = shift; ref $x ? '[' . join(',', @$x) . ']' : $x }
open my $o, '>:raw', "$dir/ofertas.json" or die;
print $o '{"mods":[', join(',', map { js($_) } @mods), ']';
for my $t (qw(ies cursos mun campus graus turnos)) {
  print $o ",\"$t\":[", join(',', map { my @p = split /\t/; @p > 1 ? '[' . join(',', map { js($_) } @p) . ']' : js($_) } @{$lists{$t}}), ']';
}
print $o ',"ofertas":[';
my $first = 1;
for my $k (@ordem) {
  my $x = $of{$k};
  my $s = join(',', map { qq("$_":[) . join(',', map { arr($_) } @{$x->{s}{$_}}) . ']' } sort { $a <=> $b } keys %{$x->{s}});
  print $o ($first ? '' : ",\n"), '[', join(',', @{$x->{a}}), ',{', $s, '}]';
  $first = 0;
}
print $o "]}\n";
close $o;
printf "ofertas=%d ies=%d cursos=%d mun=%d dups_ignoradas=%d\n", scalar(@ordem), scalar(@{$lists{ies}}), scalar(@{$lists{cursos}}), scalar(@{$lists{mun}}), $dups // 0;
