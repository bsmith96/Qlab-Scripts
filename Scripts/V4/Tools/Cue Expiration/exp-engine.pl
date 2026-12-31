use strict;
use warnings;
use Fcntl qw(:flock);
use File::Path qw(make_path);
use File::Basename qw(dirname);
use POSIX qw(setsid);
use Time::HiRes qw(sleep);
my ($op,$ws,$mode)=@ARGV;
die "workspace" unless $ws =~ /^[a-f0-9-]{36}$/i;
umask 0077;
my $base="$ENV{HOME}/Library/Caches/QLab-Expiration-V4/$ws";
make_path($base);
sub read_one {
    open my $f,'<',$_[0] or return '';
    my $s=<$f>//''; chomp $s; return $s;
}
open my $ctl,'>>',"$base/control" or die $!;
flock($ctl,LOCK_EX) or die $!;
open my $lock,'>>',"$base/worker" or die $!;
my $busy=!flock($lock,LOCK_EX|LOCK_NB);
my $old=read_one("$base/current");
my $running=$busy && $old =~ /^\d+$/ && kill(0,$old);
if ($op eq 'status') {
    print $running ? read_one("$base/$old.state") : "PARADA"; exit;
}
die "action" unless $op eq 'restart' or $op eq 'stop';
sub publish {
    open my $f,'>',"$base/new" or die $!;
    print $f $_[0]; close $f or die $!;
    rename "$base/new","$base/current" or die $!;
}
publish('stop');
my $tries=60;
until(flock($lock,LOCK_EX|LOCK_NB)){die "Monitor anterior ocupado" unless --$tries; sleep .1}
if($old =~ /^\d+$/){unlink "$base/$old.state"}
if($op eq 'stop'){print "PARADA";exit}
my $file=dirname($0)."/Cue Expiration Monitor.scpt";
die "Monitor ausente" unless -f $file;
my $pid=fork(); die $! unless defined $pid;
if(!$pid){
    close $ctl;
    setsid() or die $!;
    open STDIN,'<','/dev/null';
    open STDOUT,'>',"$base/engine.log" or die $!;
    open STDERR,'>&',\*STDOUT;
    $^F=fileno($lock);
    fcntl($lock,Fcntl::F_SETFD(),0) or die $!;
    publish($$);
    exec '/usr/bin/osascript',$file,$ws,$base,"$$",$mode;
    die $!;
}
close $lock;
for(1..60){
    sleep .1;
    my $msg=read_one("$base/$pid.state");
    if($msg){print ($running ? "Reinício · " : "Início · ");print $msg;exit}
    last if waitpid($pid,1)>0;
}
publish('stop');
die "Sem confirmação do monitor. Consulte $base/engine.log";
