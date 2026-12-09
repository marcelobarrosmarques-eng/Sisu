#!/usr/bin/perl
use strict; use warnings;
binmode STDOUT, ':raw';
for my $f (@ARGV) {
  open my $fh, '<:raw', $f or die;
  my $h = <$fh>; chomp $h; my @h = split /\t/, $h; my %i; @i{@h} = 0..$#h;
  my $vagcol = exists $i{QT_VAGAS_CONCORRENCIA} ? 'QT_VAGAS_CONCORRENCIA' : 'QT_VAGAS_OFERTADAS';
  my (%ies, %curso, %oferta, %tp, %tipo, %reg, %cat, %org, %grau, %turno, %uf, %ws, %regvag, %reginsc);
  my ($n, $vag, $insc, $nonota, $zero, $nsum, $ncnt, $min, $max, $bonus, $noinsc, $dup) = (0)x12;
  my (%seen, @top, %cursonome);
  while (my $l = <$fh>) {
    chomp $l; next if $l eq ''; $n++;
    my @v = split /\t/, $l, -1; my %r; $r{$_} = $v[$i{$_}] // '' for @h;
    $ies{$r{CO_IES}}++; $curso{$r{CO_IES_CURSO}}++;
    $cursonome{$r{NO_CURSO}}++;
    $tp{$r{TP_MOD_CONCORRENCIA}}++; $tipo{$r{TIPO_CONCORRENCIA}}++ if exists $i{TIPO_CONCORRENCIA};
    $reg{$r{DS_REGIAO_CAMPUS}}++; $cat{$r{DS_CATEGORIA_ADM}}++; $org{$r{DS_ORGANIZACAO_ACADEMICA}}++;
    $grau{$r{DS_GRAU}}++; $turno{$r{DS_TURNO}}++; $uf{$r{SG_UF_CAMPUS}}++;
    for my $c (qw(SG_IES NO_IES NO_CURSO TIPO_CONCORRENCIA NO_CAMPUS)) { next unless exists $r{$c}; $ws{$c}++ if $r{$c} =~ /^\s|\s$|\s{2,}/ }
    my $vg = $r{$vagcol}; $vag += $vg if $vg =~ /^\d+$/; $regvag{$r{DS_REGIAO_CAMPUS}} += $vg if $vg =~ /^\d+$/;
    my $in = $r{QT_INSCRICAO}; if ($in =~ /^\d+$/) { $insc += $in; $reginsc{$r{DS_REGIAO_CAMPUS}} += $in } else { $noinsc++ }
    $bonus++ if $r{NU_PERCENTUAL_BONUS} =~ /^[\d.]+$/ && $r{NU_PERCENTUAL_BONUS} > 0;
    my $nc = $r{NU_NOTACORTE};
    if ($nc eq '') { $nonota++ } elsif ($nc == 0) { $zero++ } else {
      $nsum += $nc; $ncnt++; $min = $nc if !$min || $nc < $min; $max = $nc if $nc > $max;
      push @top, [$nc, "$r{NO_CURSO} ($r{SG_IES} $r{DS_TURNO}) [$r{TP_MOD_CONCORRENCIA}] vagas=$vg insc=$in"] if $nc > 0;
    }
    my $k = join '|', @r{qw(CO_IES_CURSO DS_MOD_CONCORRENCIA)}, $r{TIPO_CONCORRENCIA}//'';
    $dup++ if $seen{$k}++;
  }
  @top = (sort { $b->[0] <=> $a->[0] } @top)[0..4];
  my $fmt = sub { my $h = shift; join ', ', map { "$_=$h->{$_}" } sort { $h->{$b} <=> $h->{$a} } keys %$h };
  print "######## $f\n";
  printf "linhas=%d IES=%d cursos(CO_IES_CURSO)=%d nomes_curso_distintos=%d vagas=%d inscricoes=%d\n", $n, scalar keys %ies, scalar keys %curso, scalar keys %cursonome, $vag, $insc;
  printf "nota_corte: vazia=%d zero=%d validas=%d media=%.2f min=%.2f max=%.2f | linhas_com_bonus=%d sem_inscricao=%d chaves_duplicadas=%d\n", $nonota, $zero, $ncnt, $ncnt?$nsum/$ncnt:0, $min, $max, $bonus, $noinsc, $dup;
  print "TP_MOD: ", $fmt->(\%tp), "\n";
  print "TIPO_CONC: ", $fmt->(\%tipo), "\n" if %tipo;
  print "Regiao: ", $fmt->(\%reg), "\n";
  print "Vagas/regiao: ", $fmt->(\%regvag), "\n";
  print "Insc/regiao: ", $fmt->(\%reginsc), "\n";
  print "Categoria: ", $fmt->(\%cat), "\n";
  print "Org: ", $fmt->(\%org), "\n";
  print "Grau: ", $fmt->(\%grau), "\n";
  print "Turno: ", $fmt->(\%turno), "\n";
  print "UFs: ", scalar(keys %uf), "\n";
  print "Espacos extras: ", $fmt->(\%ws), "\n";
  print "Top notas: \n", map { sprintf "   %.2f %s\n", @$_ } grep { defined } @top;
  my @tc = (sort { $cursonome{$b} <=> $cursonome{$a} } keys %cursonome)[0..4];
  print "Cursos com mais linhas: ", join(', ', map {"$_=$cursonome{$_}"} @tc), "\n\n";
}
