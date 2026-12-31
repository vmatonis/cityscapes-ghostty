#!/usr/bin/perl
# One sleeping clock per interactive Ghostty surface. No network or input.
use strict;
use warnings;
use POSIX qw(floor asin tan tzset);
use Time::HiRes qw(time sleep clock_gettime CLOCK_MONOTONIC);
$ENV{TZ} = "America/Chicago";
tzset();
my ($lat, $lon) = (41.8781, -87.6298);
# The settings file is replaced atomically. Only parse it when it changes.
my $time_file = __FILE__;
$time_file =~ s{[^/]+$}{cityscapes-time.conf};
my $settings = {times=>[], battery=>1, battery_seconds=>30};
my ($version, $preview_start) = ('', 0);
sub refresh_time {
    my ($now) = @_;
    my @meta = stat($time_file);
    return unless @meta;
    my $revision = join(':', @meta[1,7,9]);
    return if $revision eq $version;
    open(my $in, '<', $time_file) or return;
    my $next = {};
    while (<$in>) {
        chomp;
        next if /^#/;
        my ($key,$value) = split /=/, $_, 2;
        $next->{$key} = $value if defined $value;
    }
    close($in);
    for (qw(times date latitude longitude timezone duration real_clock battery battery_seconds)) {
        return unless defined $next->{$_};
    }
    return unless $next->{duration} > 0 && $next->{battery_seconds} > 0;
    # Changing power source should not restart a running sky preview.
    my $keep_preview = $version && join(' ', @{$settings->{times}}) eq $next->{times}
        && $settings->{duration} == $next->{duration};
    $next->{times} = [split ' ', $next->{times}];
    $next->{date} = $next->{date} ? [split ' ', $next->{date}] : undef;
    ($lat, $lon) = @{$next}{qw(latitude longitude)};
    $ENV{TZ} = $next->{timezone};
    tzset();
    ($settings, $version) = ($next, $revision);
    $preview_start = $now unless $keep_preview;
}

# Evaluate a local wall time for this date, including ranges across midnight.
# Convert each sample separately so daylight saving follows the chosen zone.
sub view_time {
    my ($now, $elapsed) = @_;
    my @times = @{$settings->{times}};
    return $now if !@times && !$settings->{date};
    require Time::Local;
    my ($sec,$min,$hour,$day,$month,$year) = localtime($now);
    my $seconds = @times ? $times[0] : $hour*3600 + $min*60 + $sec;
    if (@times == 2) {
        my $progress = ($elapsed // ($now-$preview_start)) / $settings->{duration};
        $seconds += int(($times[1]-$times[0])*($progress-floor($progress)));
    }
    my @date = $settings->{date} ? @{$settings->{date}} : ($year+1900,$month+1,$day);
    if ($seconds >= 86400) {
        # Advance the calendar date at noon, away from DST transitions.
        my $noon = Time::Local::timelocal_modern(0,0,12,$date[2],$date[1]-1,$date[0]);
        ($day,$month,$year) = (localtime($noon+86400))[3,4,5];
        @date = ($year+1900,$month+1,$day);
        $seconds -= 86400;
    }
    return Time::Local::timelocal_modern($seconds%60,int($seconds/60)%60,int($seconds/3600),
                            $date[2],$date[1]-1,$date[0]);
}

my $rad = atan2(1,1)/45;
sub wrap { $_[0] - 360 * floor($_[0]/360) }
sub sn { sin($_[0] * $rad) }
sub cs { cos($_[0] * $rad) }
sub angle { atan2($_[0], $_[1]) / $rad }

# Low-precision orbital elements, lunar corrections and parallax after
# Paul Schlyter, https://stjarnhimlen.se/comp/ppcomp.html . Angles in degrees.
sub orbit {
    my ($m, $e) = @_;
    my $a = $m * $rad;
    my $E = $a;
    for (1..3) { $E -= ($E - $e * sin($E) - $a)/(1 - $e * cos($E)) }
    return (angle(sqrt(1-$e*$e)*sin($E), cos($E)-$e), 1-$e*cos($E));
}

sub horizon {
    my ($d, $lambda, $beta, $distance) = @_;
    my $tilt = 23.4393 - 3.563e-7*$d;
    my $x = cs($lambda)*cs($beta);
    my $y = sn($lambda)*cs($beta)*cs($tilt) - sn($beta)*sn($tilt);
    my $z = sn($lambda)*cs($beta)*sn($tilt) + sn($beta)*cs($tilt);
    my $dec = asin($z)/$rad;
    my $ha = wrap(280.46061837 + 360.98564736629*($d-1.5) + $lon - angle($y,$x));
    my $az = wrap(angle(-sn($ha)*cs($dec), sn($dec)*cs($lat)-cs($dec)*cs($ha)*sn($lat)));
    my $alt = asin(sn($dec)*sn($lat) + cs($dec)*cs($lat)*cs($ha))/$rad;
    $alt -= asin(1/$distance)/$rad * cs($alt) if $distance;
    my $geometric = $alt;
    # Near-horizon atmospheric refraction under ordinary conditions.
    $alt += 1.02 / (60*tan(($alt+10.3/($alt+5.11))*$rad)) if $alt > -1;
    # Keep the compass labels in whole degrees, plus sub-degree offsets
    # so that the discs can actually slide behind a roof at the horizon.
    my ($bearing,$height) = (floor($az+0.5),floor($alt+0.5));
    my $fine = floor(($az-$bearing+0.5)*16) + 16*floor(($alt-$height+0.5)*32);
    return ($bearing%360, 0, $geometric, 0) if $alt < -0.266;
    return ($bearing%360, 1+$height, $geometric, $fine);
}

sub sky {
    my ($now, $crossings) = @_;
    my (undef,$minute,$hour) = localtime($now);
    my $d = $now/86400 - 10956;  # epoch 1999-12-31 00:00 UTC
    my $s = wrap(356.0470 + 0.9856002585*$d);
    my $w = 282.9404 + 4.70935e-5*$d;
    my ($sun) = orbit($s, 0.016709 - 1.151e-9*$d);
    $sun += $w;
    my $node = wrap(125.1228 - 0.0529538083*$d);
    my $peri = wrap(318.0634 + 0.1643573223*$d);
    my $m = wrap(115.3654 + 13.0649929509*$d);
    my ($v,$r) = orbit($m, 0.054900);
    my $u = $v+$peri;
    my $f = $m+$peri;
    my $a = 2*($f+$node-$s-$w);
    my $lambda = $node + angle(sn($u)*cs(5.1454), cs($u))
        -1.274*sn($m-$a) +0.658*sn($a) -0.186*sn($s)
        -0.059*sn(2*$m-$a) -0.057*sn($m-$a+$s) +0.053*sn($m+$a)
        +0.046*sn($a-$s) +0.041*sn($m-$s) -0.035*sn($a/2)
        -0.031*sn($m+$s) -0.015*sn(2*$f-$a) +0.011*sn($m-2*$a);
    my $beta = asin(sn($u)*sn(5.1454))/$rad
        -0.173*sn($f-$a) -0.055*sn($m-$f-$a) -0.046*sn($m+$f-$a)
        +0.033*sn($f+$a) +0.017*sn(2*$m+$f);
    my $distance = 60.2666*$r - 0.58*cs($m-$a) - 0.46*cs($a);
    my $phase = floor(wrap($lambda-$sun)*128/360+0.5) % 128;
    my ($sa,$sh,$elevation,$sunFine) = horizon($d,$sun,0,0);
    my ($ma,$mh,$moonAlt,$moonFine) = horizon($d,$lambda,$beta,$distance);
    if ($crossings) {
        # USNO conventions. horizon() has already applied lunar parallax.
        # The Moon's apparent radius varies with its distance in Earth radii.
        my $limb = $moonAlt + 34/60 + asin(0.2725/$distance)/$rad;
        return ($elevation + 6, $elevation + 50/60, $limb, $limb);
    }
    # Keep the unrounded solar angle below the horizon. The glow is halfway
    # at apparent sunrise/set (-50 arcminutes) and gone at civil dusk (-6 deg).
    my $light = ($elevation + 6) / (2*(6 - 50/60));
    my $glow = $light <= 0 ? 0 : $light >= 1 ? 255 : int(255*$light+0.5);
    return ($hour, $minute, $sa, $sh, $ma, $mh, $phase, $glow, $sunFine, $moonFine);
}

# Find civil dawn, sunset, moonrise and moonset in this local calendar day.
# Scan once per date, then bisect each bracket to the nearest second. Work
# in absolute seconds between local midnights to include 23- and 25-hour days.
my ($cached_day, @events);
sub daily_events {
    my ($when) = @_;
    my ($day,$month,$year) = (localtime($when))[3,4,5];
    my $key = join('|',$ENV{TZ},$lat,$lon,$year,$month,$day);
    return @events if defined $cached_day && $cached_day eq $key;
    require Time::Local;
    my $start = Time::Local::timelocal_modern(0,0,0,$day,$month,$year+1900);
    my ($nd,$nm,$ny) = (localtime($start+36*3600))[3,4,5];
    my $end = Time::Local::timelocal_modern(0,0,0,$nd,$nm,$ny+1900);
    @events = (1535) x 4;  # outside 0..1439, including dates without a moonrise
    my @prev = sky($start, 1);
    for (my $t=$start; $t<$end; $t+=300) {
        my $next = $t+300 < $end ? $t+300 : $end;
        my @curr = sky($next, 1);
        for my $i (0..3) {
            next if $events[$i] != 1535;
            my $sign = $i%2 ? -1 : 1;
            next unless $prev[$i]*$sign <= 0 && $curr[$i]*$sign > 0;
            my ($lo,$hi) = ($t,$next);
            while ($hi-$lo > 1) {
                my $mid = int(($lo+$hi)/2);
                if ((sky($mid,1))[$i]*$sign > 0) { $hi=$mid } else { $lo=$mid }
            }
            my ($minute,$hour) = (localtime($lo+30 < $end ? $lo+30 : $end-1))[1,2];
            $events[$i] = 60*$hour+$minute;
        }
        @prev = @curr;
    }
    $cached_day = $key;
    return @events;
}

sub sky_view {
    my ($now,$elapsed) = @_;
    refresh_time($now);
    my $when = view_time($now,$elapsed);
    my @values = sky($when);
    push @values, daily_events($when) if $settings->{almanac};
    @values[0,1] = (localtime($now))[2,1] if $settings->{real_clock};
    return @values;
}

# AppleSmartBattery uses mW for BatteryPower/SystemLoad. A single ioreg
# snapshot serves both readings. Keep the user's adapter identity out of it.
sub battery_sample {
    my %b;
    open(my $io, '-|', '/usr/sbin/ioreg', '-r', '-n', 'AppleSmartBattery', '-d', '1', '-w', '0')
        or return {};
    while (<$io>) {
        if (/^\s*"(BatteryInstalled|CurrentCapacity|MaxCapacity|ExternalConnected|IsCharging|Amperage|Voltage|AppleRawCurrentCapacity|TimeRemaining|AvgTimeToEmpty)" = (Yes|No|-?\d+)\s*$/) {
            $b{$1} = $2;
        } elsif (/^\s*"PowerTelemetryData" = /) {
            $b{$1} = $2 while /"(SystemLoad|BatteryPower)"\s*=\s*(-?\d+)/g;
        }
    }
    close($io) or return {};
    return \%b;
}

# Reuse the battery display's sample. The first tab to notice a change
# updates Ghostty for every tab. A failed read leaves the current mode alone.
sub sync_power {
    my ($sample) = @_;
    return unless $settings->{auto_mode} && defined $sample->{ExternalConnected};
    my $mode = $sample->{ExternalConnected} eq 'Yes' ? 'balanced' : 'eco';
    return if $mode eq $settings->{auto_mode};
    system("$ENV{HOME}/.config/cityscapes/cityscapes", 'power');
}

# Power code: tenths below 10 W, then whole watts + 90. 251 = unavailable,
# 252 = discharging, 253 = connected but idle. 2047 = no runtime estimate.
my $mean_load;
sub battery {
    my ($b) = @_;
    return (-1, 511, 2047) unless ($b->{BatteryInstalled} // 'Yes') eq 'Yes'
        && defined $b->{CurrentCapacity} && ($b->{MaxCapacity} // 0) > 0
        && $b->{CurrentCapacity} >= 0 && $b->{CurrentCapacity} <= $b->{MaxCapacity};
    my $pct = int(100*$b->{CurrentCapacity}/$b->{MaxCapacity}+0.5);
    my $charging = ($b->{IsCharging} // '') eq 'Yes';
    my $plugged = $charging || ($b->{ExternalConnected} // '') eq 'Yes';
    my $mv = $b->{Voltage} // 0;
    my $power = $plugged ? 253 : 252;
    if ($charging) {
        my $mw = $b->{BatteryPower} // -1;
        # Fall back to positive pack current, never the charger's rated watts.
        if ($mw <= 0 && $mv > 0 && ($b->{Amperage} // 0) > 0 && $b->{Amperage} < 50000) {
            $mw = $b->{Amperage}*$mv/1000;
        }
        $power = $mw <= 0 || $mw > 160000 ? 251 :
            $mw < 10000 ? int($mw/100+0.5) : 90+int($mw/1000+0.5);
    }

    my $load = $b->{SystemLoad} // 0;
    my $valid_load = $load > 0 && $load < 300000;
    if ($valid_load) {
        $mean_load = defined $mean_load ? 0.75*$mean_load + 0.25*$load : $load;
    }
    my $minutes = 2047;
    if (!$plugged) {
        for my $key (qw(AvgTimeToEmpty TimeRemaining)) {
            my $t = $b->{$key} // -1;
            if ($t > 0 && $t < 2047) { $minutes = $t; last }
        }
    }
    # On AC, TimeRemaining means time to full. Estimate unplugged runtime
    # from remaining mAh * mV / 1000 divided by recent system load in mW.
    my $mah = $b->{AppleRawCurrentCapacity} // 0;
    if ($minutes == 2047 && $valid_load && $pct > 0 && $mv > 0 && $mah > 0) {
        my $est = int(60*$mah*$mv/(1000*$mean_load)+0.5);
        $minutes = $est if $est >= 0 && $est < 2047;
    }
    return ($pct, $power, $minutes);
}

# Each tab gets its own satellite paths, fixed for its lifetime.
my $orbit_seed = int(rand(512));
# Ghostty 1.4 has no iDate. Use one OSC 4 update, only +/-4 out of
# 255 on extended colors. No ANSI 0-15, text, title or cursor writes.
sub packet {
    my ($pct,$power,$minutes,$hour,$min,$sa,$sh,$ma,$mh,$phase,$glow,$sunFine,$moonFine,@times) = @_;
    my @values = (400+$hour, $min+64*($phase&7), $sa, $ma,
                  $sh + (($phase>>3)&3)*128, $mh + ($phase>>5)*128,
                  ($pct & 127) | (($minutes>>9)<<7), $power, $minutes & 511, $glow, $orbit_seed,
                  $sunFine, $moonFine);
    my @slots = (101,102,103,107,108,109,113,114,115,116,104,95,96);
    if (@times) {
        # Four 9-bit remainders and four base-3 digits. A 400..480 marker
        # lets new shaders ignore ordinary palette values from older tabs.
        my $high = 0;
        $high = 3*$high + ($_ >> 9) for reverse @times;
        push @values, (map { $_ & 511 } @times), 400+$high;
        push @slots, 65,66,67,68,71;
    }
    return palette_packet(\@slots, \@values);
}

sub palette_packet {
    my ($slots,$values) = @_;
    my @colors;
    for my $i (@$slots) {
        my $v = shift @$values;
        my $index = $i-16; # xterm 6x6x6 cube, using only its inner levels
        my $red = 51 + 40*int($index/36) + ($v&7);
        my $green = 51 + 40*(int($index/6)%6) + (($v>>3)&7);
        my $blue = 51 + 40*($index%6) + ($v>>6);
        push @colors, sprintf('%d;#%02x%02x%02x',$i,$red,$green,$blue);
    }
    return "\e]4;".join(';',@colors)."\e\\";
}

# A one-shot cue writes only to the invoking tty. A newer command replaces
# its marker, so a previous effect cannot clear the next one on exit.
if (@ARGV && ($ARGV[0] eq '--event' || $ARGV[0] eq '--failure')) {
    my ($type,$id,$seconds,$fps,$inode) = @ARGV;
    my $failure = $type eq '--failure';
    exit unless -t STDOUT;
    my $cache = "$ENV{HOME}/.cache/cityscapes";
    my $kind = $failure ? 'failure' : 'event';
    my $marker = "$cache/cityscapes-$kind-".(stat(STDOUT))[6];
    if ($failure) {
        require File::Path;
        require File::Temp;
        File::Path::make_path($cache, {mode => 0700});
        my ($fh, $path) = File::Temp::tempfile(DIR => $cache);
        $inode = (stat($fh))[1];
        close $fh;
        rename($path, $marker) or do { unlink $path; exit };
        ($id,$seconds,$fps) = (1,2.20,20);
    }
    exit unless $id>=1 && $id<=14 && $fps>=1 && $fps<=60
        && $seconds>0 && $seconds<=30;
    my $owner = sub { ((stat($marker))[1] // 0) == $inode };
    my $seed = int(rand(512));
    my $start = clock_gettime(CLOCK_MONOTONIC);
    while ($owner->()) {
        my $elapsed = clock_gettime(CLOCK_MONOTONIC)-$start;
        last if $elapsed >= $seconds;
        my $tick = int($elapsed*100);
        my $seq = $failure ? palette_packet([78,79],[$tick,480+($seed&31)])
                           : palette_packet([72,73,74,77],[432+$id,$seed,$tick&511,448+($tick>>9)]);
        last unless (syswrite(STDOUT,$seq) // 0) == length($seq);
        my $wait = $start + (1+int($elapsed*$fps))/$fps - clock_gettime(CLOCK_MONOTONIC);
        sleep($wait) if $wait>0;
    }
    if ($owner->()) {
        syswrite(STDOUT, $failure ? "\e]104;78;79\e\\" : "\e]104;72;73;74;77\e\\");
        unlink($marker);
    }
    exit;
}

# Non-interactive inspection prints values only, never escape sequences.
if (@ARGV && $ARGV[0] eq '--inspect') {
    my @data = sky_view($ARGV[1] // time, $ARGV[2]);
    my @power = $settings->{battery} ? battery(battery_sample()) : (-1,511,2047);
    print join(' ', @data), "\n", unpack('H*', packet(@power, @data)), "\n";
    exit;
}
exit unless -t STDOUT;
my $shell = getppid();
my $last = '';
my (@power, $power_slot);
while ($shell > 1 && getppid() == $shell && -f $time_file) {
    my $now = time;
    my @view = sky_view($now);
    # Keep preview updates separate from the slower battery poll.
    my $slot = $version . ':' . floor($now/$settings->{battery_seconds});
    if (!@power || $slot ne $power_slot) {
        my $sample = ($settings->{battery} || $settings->{auto_mode}) ? battery_sample() : {};
        sync_power($sample);
        @power = $settings->{battery} ? battery($sample) : (-1,511,2047);
        $power_slot = $slot;
    }
    my $seq = packet(@power, @view);
    if ($seq ne $last) {
        last unless (syswrite(STDOUT, $seq) // 0) == length($seq);
        $last = $seq;
    }
    # Align samples to the quarter minute so the clock updates on time.
    my $step = @{$settings->{times}} == 2 ? 1 : 15;
    my $wait = (floor($now/$step)+1)*$step - time;
    sleep($wait) if $wait > 0 && $wait <= 15;
}
