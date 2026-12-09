#!/usr/bin/perl
# usage: consolidar.pl <saida.csv> <tsv1> <tsv2> ...
use strict; use warnings;
my $out = shift;
open my $o, '>:raw', $out or die "$out: $!";
print $o "\xEF\xBB\xBF";
my @cols = qw(ANO EDICAO CO_IES NO_IES SG_IES DS_ORGANIZACAO_ACADEMICA DS_CATEGORIA_ADM NO_CAMPUS
  NO_MUNICIPIO_CAMPUS SG_UF_CAMPUS DS_REGIAO_CAMPUS CO_IES_CURSO NO_CURSO DS_GRAU DS_TURNO
  TP_MOD_CONCORRENCIA DS_TP_MOD_CONCORRENCIA TIPO_CONCORRENCIA DS_MOD_CONCORRENCIA
  NU_PERCENTUAL_BONUS QT_VAGAS NU_NOTACORTE QT_INSCRICAO);
print $o join(';', @cols), "\r\n";
my %letra = (
  'Ampla concorrência' => 'A',
  'Lei nº 12.711/2012 - Lei de cotas' => 'L',
  'Ação afirmativa própria da instituição - tipo reserva de vagas' => 'V',
  'Ação afirmativa própria da instituição - tipo bônus' => 'B',
);
my %desc = reverse %letra;
my %tipo_padrao = (A => 'AC', V => 'V', B => 'B');
sub limpa { my $s = shift // ''; $s =~ s/\s+/ /g; $s =~ s/^ | $//g; $s }
sub num { my ($s, $dec) = @_; return '' if $s eq ''; my $v = sprintf("%.${dec}f", $s); $v =~ s/\./,/; $v }
sub csv { my $s = shift; return $s unless $s =~ /[;"]/; $s =~ s/"/""/g; qq("$s") }
my %stats;
for my $f (@ARGV) {
  open my $fh, '<:raw', $f or die;
  my $h = <$fh>; $h =~ s/\r?\n$//; my @h = split /\t/, $h; my %i; @i{@h} = 0..$#h;
  while (my $l = <$fh>) {
    $l =~ s/\r?\n$//; next if $l eq '';
    my @v = split /\t/, $l, -1; my %r; $r{$_} = limpa($v[$i{$_}]) for @h;
    my %s;
    if (exists $r{NU_ANO}) { $s{ANO} = $r{NU_ANO}; $s{EDICAO} = "$r{NU_ANO}-$r{NU_EDICAO}" }
    else { $s{ANO} = $r{EDICAO}; $s{EDICAO} = "$r{EDICAO}-1" }
    $s{$_} = $r{$_} for qw(CO_IES NO_IES SG_IES DS_ORGANIZACAO_ACADEMICA DS_CATEGORIA_ADM NO_CAMPUS
      NO_MUNICIPIO_CAMPUS SG_UF_CAMPUS DS_REGIAO_CAMPUS CO_IES_CURSO NO_CURSO DS_GRAU DS_TURNO DS_MOD_CONCORRENCIA);
    my $tp = $r{TP_MOD_CONCORRENCIA};
    $tp = $letra{$tp} // die "modalidade desconhecida: $tp" if length($tp) > 1;
    $s{TP_MOD_CONCORRENCIA} = $tp; $s{DS_TP_MOD_CONCORRENCIA} = $desc{$tp} // die "letra: $tp";
    $s{TIPO_CONCORRENCIA} = $r{TIPO_CONCORRENCIA} // ($tipo_padrao{$tp} // '');
    $s{NU_PERCENTUAL_BONUS} = num($r{NU_PERCENTUAL_BONUS} eq '' ? 0 : $r{NU_PERCENTUAL_BONUS}, 2);
    $s{QT_VAGAS} = $r{QT_VAGAS_CONCORRENCIA} // $r{QT_VAGAS_OFERTADAS};
    my $nc = $r{NU_NOTACORTE};
    $s{NU_NOTACORTE} = ($nc eq '' || $nc == 0) ? '' : num($nc, 2);
    $s{QT_INSCRICAO} = $r{QT_INSCRICAO} eq '' ? 0 : $r{QT_INSCRICAO};
    print $o join(';', map { csv($s{$_}) } @cols), "\r\n";
    my $st = $stats{$s{EDICAO}} //= {};
    $st->{linhas}++; $st->{vagas} += $s{QT_VAGAS}; $st->{insc} += $s{QT_INSCRICAO};
    if ($s{NU_NOTACORTE} ne '') { $st->{nn}++; $st->{ns} += $nc }
  }
}
for my $e (sort keys %stats) { my $s = $stats{$e};
  printf "%s linhas=%d vagas=%d inscricoes=%d notas=%d media=%.2f\n", $e, @$s{qw(linhas vagas insc nn)}, $s->{ns}/$s->{nn} }
