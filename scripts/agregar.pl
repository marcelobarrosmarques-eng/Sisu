#!/usr/bin/perl
# usage: agregar.pl <consolidado.csv> <pasta_saida>
use strict; use warnings;
use Text::ParseWords qw(parse_line);
my ($in, $dir) = @ARGV;
open my $fh, '<:raw', $in or die;
my $h = <$fh>; $h =~ s/^\xEF\xBB\xBF//; $h =~ s/\r?\n$//;
my @h = split /;/, $h;
my $nm = { 'A' => 'Ampla concorrência', 'L' => 'Lei de Cotas', 'V' => 'Ação afirmativa própria (reserva)', 'B' => 'Ação afirmativa própria (bônus)' };
my (%ano, %reg, %mod, %cur, %ies);
sub acc { my ($s, $r, $nota) = @_;
  $s->{vagas} += $r->{QT_VAGAS} || 0; $s->{insc} += $r->{QT_INSCRICAO} || 0;
}
while (my $l = <$fh>) {
  $l =~ s/\r?\n$//;
  my @v = $l =~ /"/ ? parse_line(';', 0, $l) : split(/;/, $l, -1);
  my %r; @r{@h} = @v;
  my $a = $r{ANO}; my $tp = $r{TP_MOD_CONCORRENCIA};
  my $nota = $r{NU_NOTACORTE}; $nota =~ s/,/./ if defined $nota;
  my $s = $ano{$a} //= {}; acc($s, \%r);
  $s->{ies}{$r{CO_IES}} = 1; $s->{cursos}{"$r{CO_IES_CURSO}|$r{DS_TURNO}"} = 1;
  my $g = $reg{$a}{$r{DS_REGIAO_CAMPUS}} //= {}; acc($g, \%r);
  my $m = $mod{$a}{$tp} //= {}; acc($m, \%r);
  if ($nota ne '' && $tp ne 'B') { $m->{ns} += $nota; $m->{nn}++ }
  my $c = $cur{$a}{$r{NO_CURSO}} //= {}; acc($c, \%r); $c->{of}{"$r{CO_IES_CURSO}|$r{DS_TURNO}"} = 1;
  my $i = $ies{$a}{$r{SG_IES}} //= { nome => $r{NO_IES}, uf => $r{SG_UF_CAMPUS} }; acc($i, \%r);
  $i->{ufs}{$r{SG_UF_CAMPUS}} = 1;
  if ($tp eq 'A' && $nota ne '') {
    for my $x ($s, $g, $c, $i) { $x->{ns} += $nota; $x->{nn}++ }
    if (!defined $c->{max} || $nota > $c->{max}) { $c->{max} = $nota; $c->{maxies} = $r{SG_IES} }
  }
}
sub media { my $x = shift; $x->{nn} ? sprintf('%.2f', $x->{ns}/$x->{nn}) : '' }
sub ipv { my $x = shift; $x->{vagas} ? sprintf('%.2f', $x->{insc}/$x->{vagas}) : '' }
sub out { my ($f, $hdr, @rows) = @_; open my $o, '>:raw', "$dir/$f" or die; print $o join("\t", @$hdr), "\n"; print $o join("\t", map { $_ // '' } @$_), "\n" for @rows; close $o; print "$f: ", scalar(@rows), " linhas\n" }
out('anos.tsv', [qw(ano vagas inscricoes inscricoes_por_vaga cursos instituicoes nota_ac_media)],
  map { my $s = $ano{$_}; [$_, $s->{vagas}, $s->{insc}, ipv($s), scalar(keys %{$s->{cursos}}), scalar(keys %{$s->{ies}}), media($s)] } sort keys %ano);
out('regioes.tsv', [qw(ano regiao vagas inscricoes inscricoes_por_vaga nota_ac_media)],
  map { my $a = $_; map { my $g = $reg{$a}{$_}; [$a, $_ eq 'Centro_Oeste' ? 'Centro-Oeste' : $_, $g->{vagas}, $g->{insc}, ipv($g), media($g)] } sort keys %{$reg{$a}} } sort keys %reg);
out('modalidades.tsv', [qw(ano modalidade vagas inscricoes nota_media)],
  map { my $a = $_; map { my $m = $mod{$a}{$_}; [$a, $nm->{$_}, $m->{vagas}, $m->{insc}, media($m)] } qw(A L V B) } sort keys %mod);
out('cursos.tsv', [qw(ano curso ofertas vagas inscricoes inscricoes_por_vaga nota_ac_media nota_ac_maxima ies_nota_maxima)],
  map { my $a = $_; map { my $c = $cur{$a}{$_}; [$a, $_, scalar(keys %{$c->{of}}), $c->{vagas}, $c->{insc}, ipv($c), media($c), defined $c->{max} ? sprintf('%.2f', $c->{max}) : '', $c->{maxies}] } sort keys %{$cur{$a}} } sort keys %cur);
out('instituicoes.tsv', [qw(ano sigla instituicao uf vagas inscricoes inscricoes_por_vaga nota_ac_media)],
  map { my $a = $_; map { my $i = $ies{$a}{$_}; [$a, $_, $i->{nome}, join('/', sort keys %{$i->{ufs}}), $i->{vagas}, $i->{insc}, ipv($i), media($i)] } sort keys %{$ies{$a}} } sort keys %ies);
