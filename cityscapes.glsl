// Cityscapes for Ghostty • Chicago, Lake Michigan
// BEGIN generated Cityscapes settings
// Standalone night scene. Edit the constants here, then reload Ghostty.
// CITY_EFFECT accepts CITY_RANDOM through CITY_OFF. SPACE_EFFECT accepts
// 0 (random), -1 (off), or a SPACE_* event. Durations are in seconds.
const bool LIVE_DATA = false;
const int CITY_RANDOM = 0;
const int CITY_AURORA = 1;
const int CITY_LANTERNS = 2;
const int CITY_SEARCHLIGHTS = 3;
const int CITY_AIRSHIP = 4;
const int CITY_STORM = 5;
const int CITY_DRONES = 6;
const int CITY_FIREWORKS = 7;
const int CITY_OFF = 8;
const int CITY_EFFECT = CITY_RANDOM;
const int SPACE_SATELLITE = 9;
const float SATELLITE_SECONDS = 14.0;
const int SPACE_DOGFIGHT = 10;
const float DOGFIGHT_SECONDS = 9.15;
const int SPACE_METEORS = 11;
const float METEORS_SECONDS = 4.0;
const int SPACE_COMET = 12;
const float COMET_SECONDS = 7.0;
const int SPACE_PLANET = 13;
const float PLANET_SECONDS = 16.0;
const int SPACE_UFO = 14;
const float UFO_SECONDS = 10.0;
const int SPACE_EFFECT = 0;
const float TEXT_SHADOW = 0.75;
const float TEXT_RADIUS = 1.0;
const float TEXT_GLOW = 0.05;
const float SKY_OPACITY = 0.83;
const float STAR_LIGHT = 0.44;
const float STAR_DENSITY = 0.74;
const float HORIZON_GLOW = 1.0;
const float SUNSET_WARMTH = 1.0;
const float BODY_GLOW = 0.115;
const float DISPLAY_LIGHT = 1.0;
const float CITY_LIGHT = 0.765;
const float SKY_REACH = 0.92;
const float WINDOW_LIGHT = 1.0;
const float CITY_SECONDS = 60.0;
const float EFFECT_LIGHT = 0.85;
const float WATER_HEIGHT = 21.0;
const float TEXT_REFLECTION = 0.3;
const float WAVE_STRENGTH = 1.0;
const float REFLECTIONS = 1.0;
const float WAVE_SPEED = 1.0;
const float INTRO_LIGHT = 0.84;
const float AMBIENT_LIGHT = 0.34;
const float INTERVAL = 7.0;
const float STAGGER = 0.42;
const float ASCENT = 0.52;
const float BLOOM = 1.68;
const float GRID = 164.0;
const float SPOKES = 20.0;
const float ORBIT_INTERVAL = 60.0;
const float FPS = 20.0;
const bool ECO = false;
const bool FAST_SHADOW = true;
const bool CHICAGO = true;
const bool REAL_WATER = true;
const bool CLOCK_24 = false;
const bool SHOW_SUN = true;
const bool SHOW_MOON = true;
const bool SHOW_DIRECTIONS = true;
const bool SHOW_CLOCK = true;
const bool SHOW_BATTERY = true;
const bool SHOW_BATTERY_DETAILS = true;
const bool SHOW_ALMANAC = true;
const bool SATELLITES = true;
const bool DOGFIGHTS = true;
const bool METEORS = true;
const bool COMETS = true;
const bool PLANETS = true;
const bool SAUCERS = true;
const vec3 SHADOW_COLOR = vec3(0.0078431, 0.0156863, 0.0392157);
const vec3 GLOW_COLOR = vec3(0.5137255, 0.8117647, 1.0000000);
const vec3 ZENITH = vec3(0.0078431, 0.0196078, 0.0666667);
const vec3 LOW_SKY = vec3(0.0392157, 0.0901961, 0.1803922);
const vec3 HORIZON_COLOR = vec3(0.3490196, 0.2549020, 0.0509804);
const vec3 SUN_TINT = vec3(1.0000000, 0.7607843, 0.3490196);
const vec3 MOON_TINT = vec3(0.7882353, 0.8392157, 1.0000000);
const vec3 CLOCK_TINT = vec3(0.7882353, 0.8392157, 1.0000000);
const vec3 BATTERY_TINT = vec3(0.7098039, 0.8000000, 1.0000000);
const vec3 CHARGE_TINT = vec3(0.5098039, 0.9215686, 0.7803922);
const vec3 BUILDING_TINT = vec3(0.0784314, 0.0941176, 0.2039216);
const vec3 COOL_LAMP = vec3(0.3607843, 0.6196078, 0.9411765);
const vec3 WARM_LAMP = vec3(1.0000000, 0.6509804, 0.3411765);
const vec3 WATER_TINT = vec3(0.0196078, 0.0431373, 0.0901961);
const vec3 SPARK_PINK = vec3(1.0000000, 0.4196078, 0.6784314);
const vec3 SPARK_MINT = vec3(0.3098039, 0.9607843, 0.8588235);
const vec3 SPARK_LAVENDER = vec3(0.7607843, 0.5607843, 1.0000000);
const vec3 SPARK_GOLD = vec3(1.0000000, 0.8117647, 0.3882353);
const vec3 SPARK_BLUE = vec3(0.3882353, 0.7019608, 1.0000000);
// END generated Cityscapes settings

const float TAU = 6.2831853;
const vec3 GOLD = vec3(1.0, 0.81, 0.39);
const vec3 CREAM = vec3(1.0, 0.97, 0.81);

float noise1D(float n) {
    n = fract(n * 0.1031);
    n *= n + 33.33;
    return fract(n * (n + n));
}

vec3 candy(float id) {
    float k = mod(id, 5.0);
    if (k < 1.0) return SPARK_PINK; // pink
    if (k < 2.0) return SPARK_MINT; // mint
    if (k < 3.0) return SPARK_LAVENDER; // lavender
    if (k < 4.0) return SPARK_GOLD;
    return SPARK_BLUE;              // sky
}

// A bright square, sometimes with four single-pixel points.
float glint(vec2 p, float points) {
    float d = abs(p.x) + abs(p.y);
    return d < 0.5 ? 1.0 : (d < 1.5 ? points : 0.0);
}

vec4 light(vec3 color, float power) {
    return vec4(color, 1.0) * clamp(power, 0.0, 1.0);
}

// Only evaluate the nearest spoke in each ring. All the sparks share
// the same downward acceleration, so their polar sectors stay aligned.
vec4 ring(vec2 p, float t, float radius, float count, float seed, vec3 color) {
    float phase = noise1D(seed) * TAU;
    float angle = atan(p.y, p.x + 0.0001);
    float spoke = round((angle - phase) * count / TAU);
    float id = mod(spoke, count) + seed * 37.0;
    float speed = noise1D(id);
    float theta = phase + (spoke + 0.24 * (speed - 0.5)) * TAU / count;
    vec2 dir = vec2(cos(theta), sin(theta));
    float r = radius * (0.77 + 0.30 * speed);
    float life = t / (0.72 + 0.28 * noise1D(id + 4.0));
    if (life >= 1.0) return vec4(0.0);

    // Fast expansion, then drag, fading embers and a last twinkle.
    float reach = r * (1.0 - exp2(-5.8 * t));
    vec2 head = round(dir * reach);
    float flash = step(0.78, noise1D(id + floor(t * 13.0) * 0.51));
    float shine = glint(p - head, 0.70 * flash);
    float fade = 1.0 - smoothstep(0.48, 1.0, life);
    if (shine > 0.0) {
        return light(mix(color, CREAM, 0.24 + 0.53 * flash), shine * fade);
    }

    // Streaks break into discrete, falling pixels as the burst cools.
    float tail = min(reach, r * 0.43 * (1.0 - life));
    float back = dot(head - p, dir);
    float side = abs(dot(head - p, vec2(-dir.y, dir.x)));
    if (back <= 0.0 || back > tail || side > 0.61) return vec4(0.0);
    float dash = step(0.32 * life, noise1D(id + floor(back) * 0.37));
    return light(color, fade * dash * (0.90 - 0.68 * back / tail));
}

vec4 firework(vec2 pixel, vec2 size, vec2 target, float age, float scale, float seed, float hue) {
    if (age < 0.0 || age >= ASCENT + BLOOM) return vec4(0.0);
    vec2 center = floor(target * size);
    vec2 p = pixel - center;
    float radius = min(size.x, size.y) * scale;
    vec3 color = candy(hue);

    if (age < ASCENT) {
        // A little arcing rocket with a gold fuse and a broken pixel trail.
        float height = size.y * 0.88 - center.y;
        float u = 1.0 - age / ASCENT;
        float y = round(height * u * (0.44 + 0.56 * u));
        float dy = p.y - y;
        if (dy < -1.0 || dy > 14.0 || p.y < 0.0) return vec4(0.0);
        float lean = target.x < 0.5 ? 0.18 : -0.18;
        float dx = p.x - round(lean * p.y * (1.0 - 0.4 * p.y / height));
        if (dy <= 1.0) return light(CREAM, glint(vec2(dx, dy), 0.62));
        float ember = noise1D(p.y + seed);
        if (dx == 0.0 && (dy < 7.0 || ember > 0.48))
            return light(mix(SPARK_GOLD, color, dy / 14.0), 1.0 - dy / 14.0);
        return vec4(0.0);
    }

    float t = (age - ASCENT) / BLOOM;
    p.y -= round(radius * 0.68 * t * t);
    float dist = length(p);
    if (dist > radius * 1.10 + 1.5) return vec4(0.0);
    if (dist <= 2.0 && t < 0.15)
        return light(CREAM, (1.0 - t / 0.15) * glint(p, 0.86));

    vec4 outer = ring(p, t, radius, SPOKES, seed, color);
    vec4 inner = ring(p, t, radius * 0.57, floor(SPOKES * 0.5),
                      seed + 1.7, mix(color, SPARK_GOLD, 0.65));
    return outer.a > inner.a ? outer : inner;
}

// The town uses a slightly finer pixel grid than the fireworks. In this
// coordinate system the waterfront is y = 0 and positive y points up.
float hash2(vec2 v) {
    vec3 p = fract(v.xyx * vec3(0.1031, 0.1030, 0.0973));
    p += dot(p, p.yzx + 33.33);
    return fract((p.x + p.y) * p.z);
}

vec3 nightSky(vec2 p, float height, float time, float daylight) {
    // The stars and deep blue of the upper hemisphere stay put all day.
    float h = max(0.0, height + (hash2(p) - 0.5) * 0.012);
    vec3 sky = mix(LOW_SKY, ZENITH,
                   smoothstep(0.26, 1.00, h));
    // Only the atmosphere above the rooftops catches sunlight. At dusk the
    // glow contracts toward the horizon before the last warm light goes.
    if (height < 0.50) {
        float haze = 1.0 - smoothstep(0.05, 0.50, h);
        float band = exp2(-max(0.0, h-0.10)*10.0);
        float warm = daylight * (1.0 - smoothstep(0.10, 0.32+0.18*daylight, h));
        sky += vec3(0.038, 0.100, 0.170) * haze;
        sky += vec3(0.050, 0.110, 0.176) * band * haze;
        vec3 gold = HORIZON_COLOR * (1.0 + vec3(0.971,1.181,1.308)*band);
        sky = mix(sky, gold, warm);
        // The horizon stays amber for a little while after the Sun sets.
        float dusk = 4.0*daylight*(1.0-daylight);
        sky += vec3(0.198,0.052,-0.025)*SUNSET_WARMTH*dusk*(1.0-smoothstep(0.08,0.405,h));
    }
    if (CHICAGO && p.y<102.0) {
        // Scattered lakefront light silhouettes the tallest buildings at night.
        float glow = 1.0-smoothstep(23.0,102.0,p.y);
        float district = 0.76+0.15*sin(0.037*p.x)+0.09*cos(0.081*p.x);
        sky += mix(vec3(0.096,0.11,0.18),vec3(0.072,0.046,0.018),daylight)
             * glow*district*CITY_LIGHT;
    }
    if (height < 0.18) return sky;

    // Scatter one possible star in each patch of sky. Only the brighter
    // stars get cross-shaped rays, and their pulses are out of sync.
    vec2 patchId = floor(p / 17.0);
    float pick = hash2(patchId + 19.0);
    if (pick < 1.0-STAR_DENSITY) return sky;
    vec2 offset = floor(2.0 + 13.0 * vec2(hash2(patchId), hash2(patchId + 43.0)));
    vec2 delta = mod(p, 17.0) - offset;
    float star = glint(delta, pick > 0.976 ? 0.36 : 0.0);
    if (star > 0.0) {
        float pulse = 0.80 + 0.20 * sin(time * (0.7 + pick) + 173.0 * pick);
        vec3 tint = mix(vec3(0.56, 0.73, 1.0), CREAM, hash2(patchId - 5.0));
        sky += tint * STAR_LIGHT * star * pulse * (0.22 + 0.78 * pick * pick)
             * smoothstep(0.18, 0.42, h);
    }
    return sky;
}

// Office glass, intermittent lit rooms, and a shadowed side wall.
vec3 windows(float x, float y, float width, float id, vec3 wall) {
    float column = floor(x / 3.0);
    vec2 room = vec2(column + 17.0 * id, floor(y / 3.0));
    float lit = hash2(room);
    float shade = x < floor(width * 0.72) ? 1.0 : 0.67;
    if (x > 0.0 && x < width - 1.0 && int(round(x)) % 3 == 1 && int(round(y)) % 3 == 1) {
        vec3 lamp = mix(COOL_LAMP, WARM_LAMP,
                        step(0.42, hash2(room + 2.7)));
        wall += lit > 0.59 ? lamp * (lit - 0.34) * WINDOW_LIGHT : vec3(0.029, 0.026, 0.052);
    }
    return wall * shade;
}

// Lake Michigan view. Landmark centers follow the window while their
// widths, heights and the wheel's radius stay on the same square grid.
const float WILLIS_X = 0.218;
const float HANCOCK_X = 0.765;
const float WILLIS_ROOF = 76.0;
const float HANCOCK_ROOF = 60.0;

int readValue(vec3 rgb, ivec3 base);

bool clockHands(vec2 q) {
    int h=readValue(iPalette[101],ivec3(131,131,91))-400;
    int m=readValue(iPalette[102],ivec3(131,131,131));
    if (h<0 || h>23 || m<0 || m%64>=60) return false;
    float minute=TAU*float(m%64)/60.0;
    float hour=(TAU*float(h%12)+minute)/12.0;
    vec2 arm=vec2(sin(minute),cos(minute));
    return length(q)<0.5 || q==round(arm) || q==round(2.0*arm) ||
           q==round(vec2(sin(hour),cos(hour)));
}

vec3 chicagoMast(float y, float top, float time) {
    if (y==top) return vec3(1.0,0.16,0.19)*(0.79+0.21*cos(2.6*time));
    if (top-y<=3.0) return vec3(0.51,0.32,0.38);
    return mix(COOL_LAMP,CREAM,0.68)*(mod(top-y,5.0)==0.0 ? 0.50 : 0.98);
}

// Continuous banks of office lighting with a few entire floors left dark.
vec3 office(vec2 p, vec3 wall, float warmth) {
    if (mod(p.y,2.0)!=0.0) return wall;
    float floorLight = hash2(vec2(floor(p.x/12.0),p.y));
    float lamp = hash2(vec2(floor(p.x/2.0),p.y));
    if (floorLight+lamp*0.9<0.91) return wall*1.13;
    return wall+mix(COOL_LAMP,WARM_LAMP,step(1.0-warmth,hash2(p+0.64)))*
                (0.18+0.60*lamp)*WINDOW_LIGHT;
}

vec3 chicago(vec2 p, float width, float time) {
    float x=p.x, y=p.y;
    if (y>94.0) return vec3(-1.0);
    vec3 dark=BUILDING_TINT*0.50;
    vec3 gold=mix(WARM_LAMP,CREAM,0.30);
    vec3 silver=mix(COOL_LAMP,CREAM,0.48);
    float pier=floor(width*0.875);
    float dx=x-pier;
    float d=abs(dx);
    if (y<=1.0) {
        if (y==1.0 && mod(x,5.0)==1.0)
            return mix(gold,COOL_LAMP,0.52*noise1D(x))*(0.48+0.44*noise1D(x+4.0))*WINDOW_LIGHT;
        return dark;
    }

    // Navy Pier's long arcade, terminal pavilion and slow Centennial Wheel.
    if (d<=25.0 && y<=35.0) {
        float end=abs(dx-19.0);
        if (end<=4.0 && y<=10.0+floor(sqrt(16.0-end*end))) {
            if (y>=10.0) return y==10.0 ? gold*0.72 : COOL_LAMP*0.36;
            return mod(dx,2.0)==0.0 ? WARM_LAMP*WINDOW_LIGHT*0.85 : dark;
        }
        if (y<=6.0) {
            if (y==6.0) return silver*0.47;
            return (y>=3.0 && mod(dx,3.0)!=0.0) ? gold*0.62*WINDOW_LIGHT : dark;
        }
        vec2 q=vec2(dx,y-20.0);
        float r=length(q);
        if (r<=13.7) {
            float a=atan(q.y,q.x+0.0001)-time*0.055;
            float spoke=abs(fract(a*16.0/TAU+0.5)-0.5);
            vec3 rim=mix(COOL_LAMP,SPARK_MINT,0.22+0.19*cos(4.0*a));
            if (r>=11.45 && spoke<0.19) return CREAM*WINDOW_LIGHT;
            if (r>=11.45 && r<12.65) return rim*WINDOW_LIGHT;
            if (r<=1.65) return gold*WINDOW_LIGHT;
            if (r<11.5 && (spoke*r<0.92 || abs(r-6.7)<0.48)) return rim*0.57*WINDOW_LIGHT;
        }
        if (q.y<0.0 && abs(d+q.y*0.47)<0.8) return silver*0.49;
    }

    // Dark tree line and the ribbons of amber light along the lakefront.
    if (y<=10.0) {
        float block=floor(x/5.0);
        float leaves=floor(2.0+noise1D(block+13.4)*5.0)-max(0.0,abs(mod(x,5.0)-2.0)-1.0);
        if (mod(x,11.0)==4.0 && y==6.0) return gold*WINDOW_LIGHT;
        if (y==3.0 && mod(x,7.0)<5.0) return WARM_LAMP*(0.28+0.24*noise1D(x))*WINDOW_LIGHT;
        if (y<=leaves || y<=4.0) return mix(dark,vec3(0.013,0.085,0.114),noise1D(block));
    }

    // The Museum Campus dome and colonnade at the south end of the view.
    dx=x-floor(width*0.083);
    d=abs(dx);
    if (d<=17.0 && y<=19.0) {
        if (d<=6.0 && y>=13.0 && y<=13.0+sqrt(36.0-d*d)) {
            if (y==13.0) return silver*0.59;
            return mix(COOL_LAMP,SPARK_MINT,0.54)*(0.61-dx*0.038);
        }
        if (y==12.0 || y==7.0) return gold*0.67;
        if (y<12.0) return mod(dx,3.0)==0.0 ? silver*0.56 : dark;
    }

    // Willis Tower. Asymmetric bundles step back beneath two striped masts.
    dx=x-floor(width*WILLIS_X);
    d=abs(dx);
    if (d<=14.0) {
        float top=dx< -10.0 ? 35.0 : (dx< -6.0 ? 61.0 :
                 (dx<=6.0 ? WILLIS_ROOF : (dx<=11.0 ? 48.0 : 33.0)));
        if (y<=top) {
            if (y==top) return silver*0.77;
            if (y==top-1.0 && top==WILLIS_ROOF) return gold*0.94*WINDOW_LIGHT;
            if (y==32.0 || y==33.0 || y==47.0 || y==48.0 || y==60.0 || y==61.0) return dark*0.60;
            if (dx==0.0 || d==6.0 || dx== -10.0 || dx==11.0) return BUILDING_TINT*1.24;
            vec3 glass=office(p,dark*0.82,0.45);
            return glass*(dx>=0.0 && dx<6.0 ? 0.63 : 0.96);
        }
        float mast=dx<0.0 ? 94.0 : 92.0;
        if (d==4.0 && y<=mast) return chicagoMast(y,mast,time);
        if (abs(d-4.0)==1.0 && y<=79.0) return silver*0.42;
    }

    // 875 North Michigan. Five sets of exposed diagonal trusses taper
    // toward the two beacons, with a thin line of gold at the observatory.
    dx=x-floor(width*HANCOCK_X);
    d=abs(dx);
    if (d<=11.0) {
        float edge=floor(11.0-y*0.082);
        if (y<=HANCOCK_ROOF && d<=edge) {
            if (y==HANCOCK_ROOF || y==57.0) return mix(silver,gold,0.68)*0.90*WINDOW_LIGHT;
            float crossBar=abs(mod(y,12.0)-6.0)*edge/6.0;
            if (d==edge || abs(d-crossBar)<0.62) return mix(COOL_LAMP,CREAM,0.35)*0.64;
            if (mod(y,12.0)==0.0) return COOL_LAMP*0.27;
            return office(p,dark*0.77,0.63)*0.66;
        }
        if (d==4.0 && y<=82.0) return chicagoMast(y,82.0,time+0.7);
    }

    // Ribbed white Aon Center beside Two Prudential Plaza's diamond crown.
    dx=x-floor(width*0.407);
    d=abs(dx);
    if (d<=7.0 && y<=61.0) {
        if (y==61.0) return CREAM*0.74;
        if (mod(dx,2.0)==1.0) return silver*(dx>3.0 ? 0.36 : 0.68);
        return office(p,BUILDING_TINT*1.45,0.38);
    }
    dx=x-floor(width*0.342);
    d=abs(dx);
    if (d<=8.0 && y<=65.0) {
        if (d==0.0 && y>56.0) return y==65.0 ? WARM_LAMP : silver*0.75;
        if (y>=50.0 && d<=57.0-y) return d==57.0-y ? CREAM*0.81 : gold*(0.69-dx*0.05);
        if (y<50.0 && (y<45.0 || d<=6.0))
            return mod(dx,4.0)==1.0 ? COOL_LAMP*0.34 : office(p,BUILDING_TINT,0.55);
    }

    // Marina City's paired circular parking decks and scalloped balconies.
    dx=x-floor(width*0.472);
    d=abs(abs(dx)-6.0);
    if (d<=4.0 && y<=34.0) {
        if (y==34.0) return d<3.0 ? gold*0.6 : dark;
        if (mod(y,2.0)==0.0) return silver*(0.47-0.052*d);
        return hash2(p)>0.65 && y>14.0 ? gold*0.63*WINDOW_LIGHT : dark;
    }

    // St. Regis' three staggered aquamarine glass frustums.
    dx=x-floor(width*0.556);
    if (abs(dx)<=13.0) {
        float tier=round(dx/8.0);
        float top=tier==0.0 ? 63.0 : (tier<0.0 ? 38.0 : 51.0);
        float u=dx-8.0*tier;
        float wave=abs(mod(y+9.0*tier,18.0)-9.0);
        float edge=wave>4.0 ? 4.0 : 3.0;
        if (y<=top && abs(u)<=edge) {
            vec3 glass=mix(COOL_LAMP,SPARK_MINT,0.54);
            if (y==top) return glass*0.93;
            if (y==56.0 || y==55.0) return dark;
            if (u== -edge) return glass*0.63;
            vec3 wall=glass*(0.13+0.017*wave+0.038*mod(y,2.0));
            return (wall+office(p,dark,0.45)*0.47)*(u>1.0 ? 0.66 : 1.0);
        }
    }

    // Riverfront glass tower with offset terraces and a single tall spire.
    dx=x-floor(width*0.636);
    if (abs(dx)<=10.0) {
        float top=dx< -6.0 ? 32.0 : (dx< -3.0 ? 45.0 : (dx<5.0 ? 62.0 : (dx<8.0 ? 52.0 : 23.0)));
        if (y==top || (dx==1.0 && y>=62.0 && y<=76.0)) return silver*0.86;
        if (y<top) return mod(y,3.0)==0.0 ? COOL_LAMP*0.43 :
            office(p,COOL_LAMP*(0.17+0.055*mod(dx,4.0)),0.30);
    }

    // A glowing clock face and stepped terra-cotta cap on the Wrigley Building.
    dx=x-floor(width*0.698);
    d=abs(dx);
    if (d<=6.0 && y<=47.0) {
        if (y>=38.0 && d<=floor((47.0-y)*0.5))
            return (y==38.0 || y==42.0) ? CREAM*0.88 : gold*0.72;
        if (y>=29.0 && y<38.0 && d<=4.0) {
            if (length(vec2(dx,y-33.0))<=2.5) {
                if (clockHands(vec2(dx,y-33.0))) return dark;
                return CREAM*WINDOW_LIGHT;
            }
            return silver*0.50;
        }
        if (y<29.0) return mod(dx,3.0)==0.0 ? silver*0.45 : office(p,BUILDING_TINT*1.4,0.86);
    }

    // Irregular apartment blocks recede toward the ends of the lakefront.
    float lot=floor(x/13.0);
    float u=mod(x,13.0);
    float district=0.45+0.55*smoothstep(0.0,0.15,x/width)*(1.0-smoothstep(0.79,0.96,x/width));
    float w=8.0+floor(5.0*noise1D(lot+18.0));
    float roof=floor((18.0+24.0*noise1D(lot+24.0))*district);
    if (u<w && y<roof) {
        vec3 wall=BUILDING_TINT*(0.68+noise1D(lot+53.0)*0.91);
        if (y==roof-1.0) return mix(wall,COOL_LAMP,0.21);
        if (mod(lot,3.0)==0.0) return office(p,wall,0.64)*(u>w*0.68 ? 0.59 : 0.82);
        return windows(u,y,w,lot,wall);
    }
    if (u>1.0 && u<w-2.0 && y<roof+2.0) return BUILDING_TINT;
    float farRoof=floor((21.0+18.0*noise1D(floor(x/7.0)+88.0))*district);
    if (y<=farRoof) return BUILDING_TINT*1.07+COOL_LAMP*(0.08+0.11*noise1D(floor(x/7.0)));
    return vec3(-1.0);
}

// The frontmost roof at each pixel wins. No building loops or texture files.
vec3 skyline(vec2 p, float width, float time) {
    if (CHICAGO) return chicago(p,width,time);
    float x = p.x, y = p.y;
    if (y > 79.0) return vec3(-1.0);
    if (y <= 1.0) {
        if (y == 1.0 && int(x) % 6 == 1)
            return mix(vec3(0.34, 0.46, 0.70), vec3(0.94, 0.57, 0.29), noise1D(x)) * 0.65;
        return vec3(0.036, 0.043, 0.10);
    }

    // Low waterfront warehouses, vents and rooftop water tanks.
    float lot = floor(x / 19.0);
    float u = float(int(x)%19);
    float roof = 6.0 + floor(10.0 * noise1D(lot + 39.0));
    float above = y - roof;
    vec3 ink = vec3(0.034, 0.043, 0.104);
    if (u < 18.0 && above <= 0.0) {
        if (above == 0.0) return vec3(0.14, 0.13, 0.235);
        if (mod(u, 4.0) < 2.0 && mod(y, 4.0) == 0.0 && hash2(vec2(x - mod(u, 4.0), y)) > 0.76)
            return ink + vec3(0.23, 0.145, 0.09) * WINDOW_LIGHT;
        return ink;
    }
    if (int(lot) % 5 == 2) {
        float d = abs(u - 9.0);
        if ((above < 4.0 && d == 2.0) || (above >= 4.0 && above <= 8.0 && d <= 3.0)
            || (above >= 9.0 && above < 12.0 && d <= (11.0 - above) * 2.0))
            return ink;
    } else if (u > 2.0 && u < 8.0 && above <= 2.0) return ink;

    // A stepped, illuminated crown and a needle on the west tower.
    float dx = x - floor(width * 0.255);
    float d = abs(dx);
    vec3 steel = BUILDING_TINT;
    if (d <= 10.0) {
        float tier = y < 48.0 ? 10.0 : (y < 55.0 ? 7.0 : (y < 61.0 ? 5.0 : 2.0));
        if (y <= 66.0 && d <= tier) {
            if (y >= 48.0 && (d == tier || y == 60.0 || y == 66.0))
                return vec3(0.28, 0.45, 0.68);
            if (y >= 30.0 && d == 3.0) return vec3(0.18, 0.29, 0.48);
            return windows(dx + 10.0, y, 21.0, 81.0, steel);
        }
        if (d == 0.0 && y > 66.0) {
            if (y == 79.0) return vec3(0.86, 0.23, 0.36) * (0.82 + 0.18 * sin(time * 3.0));
            return vec3(0.22, 0.33, 0.48);
        }
    }

    // Twin aerials and a cyan, beveled roof across the harbor.
    dx = x - floor(width * 0.745);
    d = abs(dx);
    if (d <= 11.0) {
        float top = 54.0 + floor((dx + 11.0) * 0.33);
        if (y <= top) {
            if (y == top || (dx == -10.0 && y > 23.0)) return vec3(0.17, 0.51, 0.63);
            return windows(dx + 11.0, y, 23.0, 93.0, vec3(0.062, 0.114, 0.21));
        }
        if (d == 6.0 && y <= 69.0)
            return y == 69.0 ? vec3(0.78, 0.21, 0.32) : steel;
    }

    // Varied apartment blocks and a hazier row of distant buildings.
    lot = floor((x + 6.0) / 15.0);
    u = float(int(x + 6.0)%15);
    float w = 10.0 + floor(6.0 * noise1D(lot + 65.0));
    roof = 14.0 + floor(29.0 * noise1D(lot + 15.0));
    if (u < w) {
        if (y == roof) return mix(vec3(0.16, 0.21, 0.34), vec3(0.21, 0.32, 0.45), noise1D(lot));
        if (y < roof) return windows(u, y, w, lot, steel * (0.70 + 0.48 * noise1D(lot + 12.0)));
        if (y <= roof + 3.0 && u > 2.0 && u < w - 3.0) return steel;
        if (int(lot) % 3 == 1 && y <= roof + 8.0 && u == 4.0) return steel;
    }
    float farRoof = 17.0 + floor(17.0 * noise1D(floor(x / 8.0) + 91.0));
    if (y <= farRoof || (mod(x, 8.0) < 4.0 && y <= farRoof + 3.0))
        return vec3(0.098, 0.169, 0.270) + 0.04 * noise1D(floor(x / 8.0));
    return vec3(-1.0);
}

vec3 harbor(vec2 p, float time, float daylight) {
    // Horizontal ripples break up vertical columns of reflected lights.
    float ripple = hash2(vec2(floor(p.x / 5.0) + floor(time * 2.0), p.y));
    float x = p.x + floor(5.0 * ripple);
    float glow = noise1D(floor(x / 7.0));
    vec3 lamp = mix(vec3(0.19, 0.37, 0.68), vec3(0.88, 0.40, 0.23), step(0.71, glow));
    vec3 reflection = mix(vec3(0.032,0.099,0.172), vec3(0.30,0.205,0.034), daylight);
    return WATER_TINT + reflection * ripple * (1.0 + p.y / 22.0)
         + lamp * glow * step(0.58, ripple) * 0.45 * (1.0 + p.y / 18.0);
}

// 3 by 5 pixel font. Digits, colon, A P M E S N W and degree sign.
const int FONT[19] = int[19](
    0x7b6f, 0x2c97, 0x73e7, 0x73cf, 0x5bc9, 0x79cf, 0x79ef, 0x7249, 0x7bef, 0x7bcf,
    0x410, 0x2bed, 0x6be4, 0x5fed, 0x79a7, 0x79cf, 0x5bfd, 0x5bed, 0x7bc0);

bool letter(vec2 p, int code) {
    if (p.x < 0.0 || p.y < 0.0 || p.y >= 5.0 || code < 0) return false;
    if (code == 13 || code == 16 || code == 17) {
        // Five columns keep M, N and W distinct at small scales.
        if (p.x >= 5.0) return false;
        bool side = p.x == 0.0 || p.x == 4.0;
        if (code == 16) return side || p.x == p.y;
        if (code == 13) return side || p.y == 2.0-abs(p.x-2.0);
        return (side && p.y < 4.0) || (p.y >= 2.0 && p.x == 2.0)
            || (p.y == 4.0 && abs(p.x-2.0) == 1.0);
    }
    if (p.x >= 3.0) return false;
    return (FONT[code] & (1 << (14 - int(p.x) - 3*int(p.y)))) != 0;
}

// Decode 9 bits from each nearly unchanged extended palette color.
// The header guards against drawing a fictitious time in an unseeded tab.
int readValue(vec3 rgb, ivec3 base) {
    if (!LIVE_DATA) return -1;
    ivec3 bits = ivec3(round(rgb * 255.0)) - base;
    if (any(lessThan(bits, ivec3(0))) || any(greaterThan(bits, ivec3(7)))) return -1;
    return bits.r + 8 * bits.g + 64 * bits.b;
}

bool clockPixel(vec2 p, int hour, int minute) {
    int h = CLOCK_24 ? hour : (hour + 11) % 12 + 1;
    if (p.x < 0.0 || p.x >= 30.0 || p.y < 0.0 || p.y > 4.0) return false;
    if (p.x < 4.0) return (CLOCK_24 || h >= 10) && letter(p, h/10);
    if (p.x < 8.0) return letter(p-vec2(4,0), h%10);
    if (p.x < 11.0) return letter(p-vec2(7,0), 10);
    if (p.x < 15.0) return letter(p-vec2(11,0), minute/10);
    if (p.x < 19.0) return letter(p-vec2(15,0), minute%10);
    if (CLOCK_24) return false;
    if (p.x < 25.0) return letter(p-vec2(21,0), hour < 12 ? 11 : 12);
    return letter(p-vec2(25,0), 13);
}

// The two compact rows use the clock's digits, with just A or P in 12h mode.
// A sun or crescent identifies the row, and each column has a rise/set arrow.
vec3 eventTimes(vec3 sky, vec2 p) {
    int high = readValue(iPalette[71], ivec3(91,171,91)) - 400;
    if (high < 0 || high > 80) return sky;
    bool moon = p.y >= 7.0;
    float y = p.y - (moon ? 8.0 : 0.0);
    vec3 tint = moon ? MOON_TINT : SUN_TINT;
    bool ink = false;
    if (p.x < 8.0) {
        vec2 q = vec2(p.x-3.0,y-2.0);
        if (moon) ink = length(q) <= 3.0 && length(q-vec2(1.5,-1.0)) > 2.5;
        else ink = length(q) <= 1.5 || (max(abs(q.x),abs(q.y)) == 3.0 && q.x*q.y == 0.0)
              || (abs(q.x) == 2.0 && abs(q.y) == 2.0);
    } else if (y >= 0.0 && y < 5.0) {
        bool setting = p.x >= 43.0;
        float x = p.x - (setting ? 44.0 : 9.0);
        if (x < 5.0) {
            float tip = setting ? 4.0-y : y;
            ink = x == 2.0 || (tip <= 2.0 && abs(x-2.0) == tip);
        } else {
            int col = (moon ? 2 : 0) + (setting ? 1 : 0);
            int low = readValue(iPalette[65+col],ivec3(91,131,91+40*col));
            int divisor = moon ? (setting ? 27 : 9) : (setting ? 3 : 1);
            int minutes = low + 512*((high/divisor)%3);
            if (low < 0) return sky;
            x -= 6.0;
            if (minutes >= 1440) ink = y == 2.0 && ((x >= 6.0 && x <= 9.0) || (x >= 12.0 && x <= 15.0));
            else if (x < 24.0) ink = clockPixel(vec2(x,y), minutes/60, minutes%60);
        }
    }
    return ink ? mix(sky, tint, DISPLAY_LIGHT*0.78) : sky;
}

bool directionPixel(vec2 p, int az, int alt) {
    // Eight compass points followed by elevation above the horizon.
    int dir = ((az+22)/45)%8;
    int lead = dir <= 1 || dir == 7 ? 16 : (dir == 2 ? 14 : (dir == 6 ? 17 : 15));
    int end = dir % 2 == 0 ? -1 : (dir < 4 ? 14 : 17);
    if (end == -1 && p.x < 10.0) return letter(p-vec2(2,0), lead);
    float second = lead == 16 ? 6.0 : 4.0;
    if (p.x < second) return letter(p, lead);
    if (p.x < 11.0) return letter(p-vec2(second,0), end);
    if (p.x < 16.0) return letter(p-vec2(12,0), alt/10);
    if (p.x < 20.0) return letter(p-vec2(16,0), alt%10);
    return letter(p-vec2(20,0), 18);
}

// A south-facing panorama: the east quarter is on the left. Compress
// the high sky to give the last few degrees of rise/set room at the roofs.
vec2 skyPosition(vec2 size, int az, int alt, int fine) {
    float bearing = float(az) + (float(fine%16)+0.5)/16.0 - 0.5;
    float elevation = max(0.0, float(alt) + (float(fine/16)+0.5)/32.0 - 0.5 + 0.266);
    float city = min(1.0, size.x/size.y*(240.0/206.0));
    float rise = 1.0 - exp2(-elevation/15.0);
    float horizon = 1.0 - city*(0.156 + (WATER_HEIGHT-14.0)/240.0 + 0.068*(1.0-exp2(-elevation)));
    float x = size.x*bearing/360.0;
    float y = mix(horizon, 0.055, rise)*size.y;
    float clearance = SHOW_ALMANAC ? 52.0 : 34.0;
    return floor(vec2(x, max(y, x > size.x-90.0 ? clearance : 20.0)));
}

vec3 objectColor(vec3 sky, vec2 pixel, vec2 center, vec2 size, int az, int alt, float phase, bool moon) {
    vec2 p = pixel-center;
    if (alt < 0 || abs(p.x)>13.0 || p.y>12.0) return sky;
    // The disk can dip behind buildings. Keep the whole compass label
    // in open sky, including where its edges would cross the two towers.
    float grid = max(240.0/size.y,206.0/size.x);
    float roof = 65.0;
    if (abs(center.x-size.x*0.255)<12.0+12.0/grid) roof = 94.0;
    if (abs(center.x-size.x*0.745)<12.0+12.0/grid) roof = 84.0;
    if (CHICAGO) {
        float margin=12.0+15.0/grid;
        roof = 59.0;
        if (center.x>size.x*0.342-margin && center.x<size.x*0.636+margin) roof=91.0;
        if (abs(center.x-size.x*0.698)<margin) roof=max(roof,62.0);
        if (abs(center.x-size.x*HANCOCK_X)<margin) roof=97.0;
        if (abs(center.x-size.x*WILLIS_X)<margin) roof=109.0;
    }
    float labelY = min(center.y-14.0,floor(size.y-(roof+WATER_HEIGHT-14.0)/grid)-7.0);
    vec3 tint = moon ? MOON_TINT : SUN_TINT;
    if (SHOW_DIRECTIONS && directionPixel(vec2(p.x+11.0,pixel.y-labelY), az, alt))
        return mix(sky, tint, 0.78);
    if (p.y < -12.0) return sky;
    float r = length(p);
    if (!moon) tint = mix(vec3(1.0,0.48,0.15),tint,smoothstep(0.0,9.0,float(alt)));
    vec3 halo = sky + tint * (BODY_GLOW * (1.0 - smoothstep(3.0,11.0,r)));
    if (moon) {
        if (r > 6.2) return halo;
        float z = sqrt(max(0.0, 38.5 - dot(p,p)));
        bool sunlit = p.x * sin(phase) - z * cos(phase) > 0.0;
        vec3 rock = sunlit ? tint : vec3(0.20,0.24,0.43);
        if (length(p-vec2(-2,-2)) < 1.5 || length(p-vec2(2,3)) < 1.2) rock *= 0.82;
        return mix(sky, rock, 0.90);
    }
    if (r <= 5.1) return mix(tint, CREAM, 0.44 - 0.08*p.y);
    if (r >= 6.5 && r <= 8.5 && (p.x*p.y == 0.0 || abs(p.x) == abs(p.y))) return tint * 0.78;
    return halo;
}

// The second line contains charging watts and the estimated unplugged
// runtime. On battery, the remaining time goes directly below the percent.
bool percentPixel(vec2 p, int pct) {
    if (p.x < 18.0) return pct == 100 && letter(p-vec2(14,0), 1);
    if (p.x < 22.0) return pct >= 10 && letter(p-vec2(18,0), (pct/10)%10);
    if (p.x < 26.0) return letter(p-vec2(22,0), pct%10);
    float x = p.x-26.0;
    return x+p.y == 4.0 || (x == 0.0 && p.y == 0.0) || (x == 4.0 && p.y == 4.0);
}

bool wattsPixel(vec2 p, int power) {
    // A plug indicates AC with charging paused. The bolt means charging.
    float x = p.x - 3.0, y = p.y;
    if (x >= 0.0 && x < 5.0) {
        if (power == 253) return (y == 0.0 && (x == 1.0 || x == 3.0))
            || y == 1.0 || (y == 2.0 && abs(x-2.0) <= 1.0) || (x == 2.0 && y >= 3.0);
        return y == 2.0 || (y < 2.0 && abs(x+y-2.5) == 0.5)
            || (y > 2.0 && abs(x+y-5.5) == 0.5);
    }
    if (p.x >= 23.0) return letter(p-vec2(23,0), 17);
    if (power == 251) return p.y == 2.0 && p.x >= 15.0 && p.x < 21.0;
    int value = power == 253 ? 0 : (power >= 100 ? power-90 : power);
    if (p.x >= 18.0) return letter(p-vec2(18,0), value%10);
    if (power < 100) {
        if (p.x == 16.0 && p.y == 4.0) return true;
        return letter(p-vec2(12,0), value/10);
    }
    if (p.x >= 14.0) return value >= 10 && letter(p-vec2(14,0), (value/10)%10);
    return value >= 100 && letter(p-vec2(10,0), 1);
}

bool runtimePixel(vec2 p, int minutes) {
    // A tilde distinguishes a duration estimate from the clock above it.
    float x = p.x, y = p.y;
    if (minutes == 2047) return y == 2.0 && ((x >= 10.0 && x <= 13.0) || (x >= 16.0 && x <= 19.0));
    int hrs = minutes/60;
    if (x < 10.0) {
        float wave = x - (hrs < 10 ? 4.0 : 0.0);
        if (wave >= 0.0 && wave <= 4.0)
            return (wave == 1.0 || wave == 4.0) ? y == 1.0 : y == 2.0;
        return hrs >= 10 && letter(p-vec2(6,0), hrs/10);
    }
    if (x < 14.0) return letter(p-vec2(10,0), hrs%10);
    if (x < 18.0) return x == 14.0 || (y == 2.0 && x == 15.0) || (x == 16.0 && y >= 2.0);
    if (x < 22.0) return letter(p-vec2(18,0), (minutes%60)/10);
    if (x < 26.0) return letter(p-vec2(22,0), minutes%10);
    return y >= 2.0 && (y == 2.0 || mod(x,2.0) == 0.0);
}

vec3 batteryDisplay(vec3 sky, vec2 p) {
    int level = readValue(iPalette[113], ivec3(131,211,91));
    int power = readValue(iPalette[114], ivec3(131,211,131));
    int low = readValue(iPalette[115], ivec3(131,211,171));
    int pct = level%128;
    // Old tabs and unavailable sensors must never look like a valid reading.
    if (level < 0 || pct > 100 || power < 0 || power > 253 || low < 0) return sky;
    bool plugged = power != 252;
    vec3 tint = plugged ? CHARGE_TINT : BATTERY_TINT;
    if (!plugged && pct <= 20) tint = pct <= 10 ? vec3(1.0,0.48,0.58) : GOLD;
    if (p.y < 5.0 && p.x < 31.0) {
        float x = p.x - (pct == 100 ? 0.0 : (pct < 10 ? 8.0 : 4.0));
        if (x >= 0.0 && x <= 11.0) {
            bool edge = x == 0.0 || x == 10.0 || (x < 10.0 && (p.y == 0.0 || p.y == 4.0));
            bool tip = x == 11.0 && p.y >= 1.0 && p.y <= 3.0;
            bool bar = p.y == 2.0 && x >= 2.0 && x < 2.0 + round(7.0*float(pct)/100.0);
            if (edge || tip || bar) return mix(sky,tint,0.90);
        } else if (percentPixel(p,pct)) return mix(sky,tint,0.87);
    } else if (SHOW_BATTERY_DETAILS && p.y >= 8.0) {
        p.y -= 8.0;
        if (plugged && p.x < 31.0 && wattsPixel(p,power))
            return mix(sky,vec3(0.87,0.82,0.61),0.80);
        if (plugged) p.x -= 36.0;
        if (p.x >= 0.0 && p.x < 31.0 && runtimePixel(p, low + 512*(level/128)))
            return mix(sky,vec3(0.70,0.77,0.96),0.80);
    }
    return sky;
}

// Smooth noise for wind ripples, evaluated only inside the strip of water.
float swell(vec2 p) {
    vec2 tile = floor(p);
    vec2 w = fract(p);
    w = w*w*(3.0-2.0*w);
    return mix(mix(hash2(tile),hash2(tile+vec2(1,0)),w.x),
               mix(hash2(tile+vec2(0,1)),hash2(tile+vec2(1,1)),w.x),w.y);
}

// A vertical path of light under a visible Sun or Moon. The top of the
// reflection follows the bearing of the disc, including near the horizon.
vec3 lightPath(float u, float depth, float slope, float crest, bool moon) {
    int az = moon ? readValue(iPalette[107],ivec3(131,171,91))
                  : readValue(iPalette[103],ivec3(131,131,171));
    int level = moon ? readValue(iPalette[109],ivec3(131,171,171))
                     : readValue(iPalette[108],ivec3(131,171,131));
    if (az < 0 || az >= 360 || level < 0 || level%128 == 0) return vec3(0);
    float dx = (u-float(az)/360.0)*iResolution.x/iResolution.y;
    float band = (dx + slope*0.015)/(0.018+0.035*depth);
    float strength = moon ? 0.42 : HORIZON_GLOW;
    if (moon) {
        int m = readValue(iPalette[102],ivec3(131,131,131));
        int sun = readValue(iPalette[108],ivec3(131,171,131));
        float phase = TAU*float(m/64+8*(sun/128)+32*(level/128))/128.0;
        strength *= 0.5-0.5*cos(phase);
    }
    vec3 color = moon ? MOON_TINT : mix(SUN_TINT,CREAM,0.38);
    return color * strength * exp2(-band*band) * (0.04+0.82*crest);
}

// Fine waves narrow toward the quay. Distort the mirrored skyline before
// sampling its windows. The water height never scales the buildings.
vec3 water(vec2 xy, float width, float seconds, float daylight, out vec2 bend) {
    float d = clamp(1.0-xy.y/WATER_HEIGHT,0.0,1.0);
    float t = seconds*WAVE_SPEED;
    float z = log2(1.0+3.0*d);
    vec2 p = vec2(xy.x*0.105, z*19.0);
    float roll = swell(p*vec2(0.45,0.32)+vec2(t*0.24,t*0.51));
    float crossWave = swell(p+vec2(-t*0.53, t*0.85+roll*1.9));
    float fine = swell(p*vec2(2.4,2.15)+vec2(t*0.79, -t*1.1+roll*3.3));
    float slope = (roll*0.8+crossWave*1.3+fine*0.9-1.5)*WAVE_STRENGTH;
    float crest = smoothstep(0.28,0.92,slope);
    bend = vec2(slope*(0.55+4.2*d), (crossWave-fine)*WAVE_STRENGTH*(2.0+13.0*d));
    float x = xy.x+bend.x;
    float height = max(1.0,1.0+(CHICAGO ? 78.0 : 36.0)*d+bend.y);
    vec3 mirror = skyline(floor(vec2(x,height)),width,seconds);
    vec3 sky = mix(LOW_SKY*1.45,HORIZON_COLOR*1.25,daylight);
    if (mirror.r < 0.0) mirror = sky;
    // A grazing view reflects more sky. Nearby water shows its deeper tint.
    vec3 body = WATER_TINT * (1.0+0.34*slope);
    vec3 shine = mix(mirror,sky,0.22+0.13*slope)*(0.77-0.42*d);
    vec3 quay = skyline(vec2(floor(x),1.0),width,seconds);
    shine += quay * (0.25+crest*0.95)*exp2(-1.55*d)*WINDOW_LIGHT;
    shine += sky*crest*0.30;
    if (SHOW_SUN) shine += lightPath(xy.x/width,d,slope,crest,false);
    if (SHOW_MOON) shine += lightPath(xy.x/width,d,slope,crest,true);
    return clamp(body + REFLECTIONS*shine,0.0,1.0);
}

vec3 almanac(vec3 sky, vec2 fragCoord) {
    int hour = readValue(iPalette[101], ivec3(131,131,91)) - 400;
    int m = readValue(iPalette[102], ivec3(131,131,131));
    if (hour < 0 || hour > 23 || m < 0 || m%64 > 59) return sky;
    float unit = max(1.0, round(min(iResolution.x/296.0, iResolution.y/232.0)));
    vec2 p = floor(fragCoord / unit);
    vec2 size = floor(iResolution.xy / unit);
    if (SHOW_CLOCK && clockPixel(p - vec2(size.x-(CLOCK_24 ? 24.0 : 35.0), 5.0), hour, m%64))
        return mix(sky, CLOCK_TINT, 0.85*DISPLAY_LIGHT);

    vec2 statusPos = p - vec2(size.x-71.0, 5.0);
    if (SHOW_BATTERY && statusPos.x >= 0.0 && statusPos.x < 67.0 && statusPos.y >= 0.0 && statusPos.y < 13.0)
        return mix(sky, batteryDisplay(sky, statusPos), DISPLAY_LIGHT);

    float firstRow = SHOW_BATTERY && SHOW_BATTERY_DETAILS ? 21.0 : (SHOW_BATTERY || SHOW_CLOCK ? 13.0 : 5.0);
    vec2 info = p - vec2(size.x-79.0, firstRow);
    if (SHOW_ALMANAC && info.x >= 0.0 && info.x < 74.0 && info.y >= -1.0 && info.y <= 14.0)
        return eventTimes(sky, info);

    int sa = readValue(iPalette[103], ivec3(131,131,171));
    int ma = readValue(iPalette[107], ivec3(131,171,91));
    int sh = readValue(iPalette[108], ivec3(131,171,131));
    int mh = readValue(iPalette[109], ivec3(131,171,171));
    if (sa<0 || ma<0 || sa>359 || ma>359 || sh<0 || mh<0) return sky;
    int sunAlt = sh%128 - 1;
    int moonAlt = mh%128 - 1;
    float phase = TAU * float(m/64 + 8*(sh/128) + 32*(mh/128))/128.0;
    int sunFine = readValue(iPalette[95], ivec3(131,91,91));
    int moonFine = readValue(iPalette[96], ivec3(131,91,131));
    vec2 sunPos = skyPosition(size,sa,sunAlt,max(0,sunFine));
    vec2 moonPos = skyPosition(size,ma,moonAlt,max(0,moonFine));
    if (SHOW_SUN && SHOW_MOON && sunAlt >= 0 && moonAlt >= 0 && abs(sunPos.x-moonPos.x)<24.0 && abs(sunPos.y-moonPos.y)<26.0)
        moonPos.x = sunPos.x + (moonPos.x < sunPos.x ? -25.0 : 25.0);
    if (SHOW_SUN) sky = objectColor(sky, p,sunPos,size, sa, sunAlt, 0.0, false);
    if (SHOW_MOON) sky = objectColor(sky, p,moonPos,size, ma, moonAlt, phase, true);
    return sky;
}

// Standalone has no per-tab clock packet. Keep a stable seed so resizing
// never interrupts a scene. Each round still gets a fresh shuffle.
float sceneSeed() {
    int seed = readValue(iPalette[104],ivec3(131,131,211));
    return seed < 0 ? 84.0 : float(seed);
}

// Alternate two shuffled groups of three. Each group uses a random start
// and direction, so every round visits all six, even across tab resizes.
int shuffleSix(float slot, float seed) {
    float lane = mod(slot + step(0.5,noise1D(seed)), 2.0);
    float key = seed + 7.31*floor(slot/6.0) + lane*2.51;
    float offset = floor(noise1D(key+1.3)*3.0);
    float stride = 1.0 + step(0.5,noise1D(key+2.4));
    return int(2.0*mod(offset + floor(mod(slot,6.0)/2.0)*stride,3.0) + lane);
}

vec3 aurora(vec3 sky, vec2 p, float t, float seed, float reach) {
    // Two folds move at different speeds. Narrow rays hang above each hem.
    float lift = max(0.0,reach-100.0);
    float stretch = min(3.8,1.0+lift/58.0);
    for (int layer=0; layer<2; ++layer) {
        float k = float(layer);
        float x = p.x*(0.032+0.014*k)+seed+t*(0.38-0.63*k);
        float fold = sin(x+1.7*sin(0.47*x+t*0.21))+0.55*sin(2.2*x+1.8*k);
        float d = p.y - 51.0 - k*15.0 - (8.0+0.055*lift)*fold - lift*(0.13+0.20*k);
        float ray = 0.60+0.40*swell(vec2(0.63*p.x+fold,t*0.9+k));
        float veil = smoothstep(-3.0,1.5,d)*exp2(-max(d,0.0)*0.103/stretch)*ray;
        vec3 tint = mix(SPARK_MINT,SPARK_LAVENDER,smoothstep(-2.0,17.0,d/stretch+9.0*k));
        sky += tint*veil*(0.40+0.08*sin(x));
    }
    return sky;
}

vec3 lanterns(vec3 sky, vec2 p, float t, float seed) {
    // One paper lantern per wind lane, with independent drift and flame.
    for (int layer=0; layer<2; ++layer) {
        float k = float(layer);
        float laneWidth = 27.0+20.0*k;
        float wind = p.x - t*(1.8+k) + seed + k*17.0;
        float lane = floor(wind/laneWidth);
        float id = noise1D(lane+seed+k*9.3);
        float u = fract(t*(0.048+0.022*id+0.013*k)+noise1D(lane+seed+3.4*k));
        vec2 q = round(vec2(mod(wind,laneWidth)-laneWidth*0.5-4.0*sin(t*0.74+lane),
                            p.y - (19.0+91.0*u)));
        if (abs(q.y)>12.0) continue;
        float flame = 0.9+0.10*sin(t*7.2+id*TAU);
        vec3 silk = mix(vec3(1.0,0.21,0.055),SPARK_GOLD,id*0.72);
        sky += silk*exp2(-dot(q,q)/(15.0+23.0*k))*flame*0.25;
        float dx = abs(q.x), dy = abs(q.y);
        if (dy<=2.0+k && dx<=1.0+k && dx+dy<=2.0+2.0*k) {
            float heat = max(0.0,1.0-0.36*dx-0.33*abs(q.y+1.0));
            sky = mix(silk,CREAM,heat*flame)*mix(0.72,1.0,k);
            if (q.y==-2.0-k) sky *= 0.6;
        }
        if (q.y==-3.0-k && dx==0.0) sky = SPARK_GOLD*flame;
    }
    return sky;
}

vec3 searchlights(vec3 sky, vec2 p, float width, float t, float seed, float reach) {
    // Moving beams from the waterfront frame a pair on the two tall roofs.
    for (int i=0;i<4;++i) {
        bool east = i%2==1, high = i>=2;
        float base = high ? 0.255 : 0.096;
        float origin = east ? 1.0-base : base;
        float roof = high ? (east ? 60.0 : 66.0) : 13.0;
        if (CHICAGO) {
            origin = high ? (east ? HANCOCK_X : WILLIS_X) : (east ? 0.875 : 0.083);
            roof = high ? (east ? HANCOCK_ROOF : WILLIS_ROOF) : 9.0;
        }
        float x = floor(width*origin);
        float y = p.y - roof;
        if (y<0.0) continue;
        // Narrow the sweep in a tall split so the shafts stay in view.
        float aspect = min(1.0,width/(1.85*reach));
        float angle = aspect*(east ? -1.0 : 1.0)*(0.60+0.74*sin(t*(0.51+0.07*float(i))+seed+float(i)*1.85));
        float side = abs(p.x-x-y*angle);
        float radius = 1.25+y*aspect*(high ? 0.133 : 0.092);
        if (side>2.5*radius) continue;
        float beam = 1.0-smoothstep(0.32,1.0,side/radius);
        vec3 tint = east ? (high ? SPARK_MINT : SPARK_PINK) : (high ? SPARK_GOLD : SPARK_BLUE);
        float haze = exp2(-1.3*side*side/(radius*radius));
        float fade = 1.0/(1.0+0.016*y*min(1.0,205.0/reach));
        sky += tint*(0.48*beam+0.18*haze)*fade;
    }
    return sky;
}

vec3 airship(vec3 sky, vec2 p, float width, float u, float seed) {
    if (noise1D(seed)<0.5) p.x = floor(width)-p.x;
    vec2 q = p-round(vec2(mix(-28.0,width+28.0,u),72.0+5.0*sin(TAU*2.0*u+seed)));
    float x=q.x, y=q.y;
    if (abs(x)>25.0 || abs(y)>13.0) return sky;
    // Tail fins and a spinning propeller behind a ribbed envelope.
    if (x>=-21.0 && x<=-12.0 && abs(y)<=min(7.0, -x-11.0))
        sky = abs(y)==6.0 ? CREAM : SPARK_PINK*0.66;
    if (x==-22.0 && abs(y)<=mod(floor(u*112.0),3.0)) sky = SPARK_GOLD;
    float r = x*x/325.0+y*y/52.0;
    if (r<=1.0) {
        vec3 hull = mix(SPARK_BLUE*0.3,CREAM,smoothstep(-6.0,8.0,y));
        if (abs(y)<=1.0) hull = mix(SPARK_PINK,SPARK_LAVENDER,0.4);
        if (mod(round(x+0.028*x*y*y/6.0),6.0)==0.0) hull *= 0.81;
        if (abs(x)+abs(y)<=3.0) hull = abs(x*y)==0.0 ? CREAM : SPARK_GOLD;
        sky = hull*(1.0-0.30*r);
    }
    if (x>=-5.0 && x<=7.0 && y<=-7.0 && y>=-10.0)
        sky = (y==-8.0 && mod(x,3.0)!=1.0) ? SPARK_GOLD : COOL_LAMP*0.55;
    if (y==8.0 && x==0.0) sky = mix(SPARK_PINK,CREAM,step(0.84,cos(u*TAU*9.0)));
    return sky;
}

float boltX(float y, float seed) {
    float i = floor(y*0.25);
    float f = fract(y*0.25);
    return round(7.0*mix(noise1D(seed+i),noise1D(seed+i+1.0),f)+3.0*sin(0.24*y+seed));
}

vec3 storm(vec3 sky, vec2 p, float width, float t, float seed) {
    // Cold rain, a rolling shelf cloud and short, localized forked strikes.
    float cloud = swell(vec2(p.x*0.044+t*0.34,p.y*0.12));
    float haze = smoothstep(61.0,87.0,p.y+cloud*11.0);
    sky = mix(sky,vec3(0.13,0.19,0.33)*(0.50+cloud),haze*0.89);
    float pass = floor(t/4.6);
    float age = mod(t,4.6) - (0.64+1.4*noise1D(seed+pass));
    if (age>=0.0 && age<0.66 && p.y<=90.0) {
        float id = seed+pass*7.3;
        float x = p.x-floor(width*(0.16+0.67*noise1D(id+0.6)));
        float y = 90.0-p.y;
        float pulse = (1.0-smoothstep(0.06,0.65,age))*smoothstep(0.0,0.1,age);
        float d = abs(x-boltX(y,id)-round(y*0.18));
        if (y>22.0 && y<46.0)
            d = min(d,abs(x-boltX(y,id)-4.0+round((y-22.0)*0.58)));
        vec3 tint = mix(SPARK_BLUE,SPARK_LAVENDER,0.54);
        sky += tint*pulse*(0.45*exp2(-0.002*x*x)+0.45*exp2(-d));
        if (d<0.5) sky += CREAM*pulse;
    }
    vec2 rain = vec2(p.x-floor(p.y*0.25), p.y+floor(t*68.0));
    rain.y += floor(19.0*noise1D(floor(rain.x/7.0)+seed));
    vec2 cell = floor(rain/vec2(7.0,19.0));
    vec2 drop = mod(rain,vec2(7.0,19.0));
    if (drop.x==floor(hash2(cell+seed)*7.0) && drop.y<5.0)
        sky += SPARK_BLUE*(0.18-0.03*drop.y);
    return sky;
}

const int HEART[9] = int[9](2,3,4,5,5,5,4,3,1);
vec3 drones(vec3 sky, vec2 p, float width, float u, float seed) {
    // Two ascending rows meet in a heart. Each column lifts at its own time.
    float x = p.x-floor(width*0.5);
    float col = round(x/3.0);
    if (abs(col)>8.0) return sky;
    float lag = 0.12*noise1D(seed+col);
    float lift = smoothstep(0.0,0.30,u-lag)*(1.0-smoothstep(0.60,0.90,u-lag));
    float pulse = 0.5+0.5*cos(TAU*(u*4.0-abs(col)*0.028));
    float top = float(HEART[int(abs(col))]);
    float y = p.y - round(mix(15.0,71.0+1.7*pulse,lift));
    float dy = min(abs(y-3.0*top),abs(y-3.0*(abs(col)-7.0)));
    float dx = x-3.0*col;
    float power = exp2(-0.72*(dy*dy+dx*dx));
    vec3 led = mix(SPARK_PINK,SPARK_LAVENDER,pulse);
    return sky + led*(0.13*exp2(-0.13*dy*dy)+power) + CREAM*step(0.97,power)*pulse*0.32;
}

vec3 cityShow(vec3 base, vec2 p, float width, float age, float lengthSec, int kind, float seed) {
    float u = clamp(age/lengthSec,0.0,1.0);
    float fade = smoothstep(0.0,0.08,u)*(1.0-smoothstep(0.91,1.0,u));
    bool high = kind==CITY_SEARCHLIGHTS || kind==CITY_AURORA;
    float top = high ? SKY_REACH*max(240.0,206.0*iResolution.y/iResolution.x)-WATER_HEIGHT
                     : min(105.0,120.0-WATER_HEIGHT);
    float falloff = high ? max(12.0,0.32*(top-65.0)) : 12.0;
    fade *= 1.0-smoothstep(top-falloff,top,p.y);
    if (fade<=0.0) return base;
    vec3 result = base;
    if (kind==CITY_AURORA) result = aurora(base,p,age,seed,top);
    else if (kind==CITY_LANTERNS) result = lanterns(base,p,age,seed);
    else if (kind==CITY_SEARCHLIGHTS) result = searchlights(base,p,width,age,seed,top);
    else if (kind==CITY_AIRSHIP) result = airship(base,p,width,u,seed);
    else if (kind==CITY_STORM) result = storm(base,p,width,age,seed);
    else if (kind==CITY_DRONES) result = drones(base,p,width,u,seed);
    return mix(base,result,EFFECT_LIGHT*fade);
}

vec3 satellite(vec3 sky, vec2 fragCoord, float time, float seed) {
    float u = time / SATELLITE_SECONDS;
    if (u < 0.0 || u > 1.0) return sky;

    vec2 size = iResolution.xy;
    float unit = max(1.0, round(min(size.x/370.0, size.y/265.0)));
    bool eastbound = noise1D(seed+3.5) < 0.5;
    float across = eastbound ? u : 1.0-u;
    float x = mix(-10.0*unit, size.x+10.0*unit, across);
    if (abs(fragCoord.x-x) > 10.0*unit) return sky;
    float a = 0.145 + 0.258*noise1D(seed+1.3);
    float b = 0.145 + 0.258*noise1D(seed+5.6);
    float bow = (0.5-noise1D(seed+4.7))*0.12;
    float y = (mix(a,b,u) + 4.0*bow*u*(1.0-u))*size.y;
    y = clamp(y, 24.0*unit, size.y*0.50 - 7.0*unit);
    vec2 p = floor((fragCoord - floor(vec2(x,y)))/unit + 0.5);
    if (abs(p.y)>6.0 || abs(p.x)>8.0) return sky;

    // Tilted blue solar panels, gold struts and a glint on the little dish.
    float tilt = (a < b ? 1.0 : -1.0) * (eastbound ? 1.0 : -1.0);
    p.y -= round(tilt*p.x*0.30);
    float d = abs(p.x);
    vec3 color;
    float model = noise1D(seed+6.3);
    if (model > 0.67) {
        // A barrel telescope with paired transverse solar arrays.
        if (d <= 4.0 && abs(p.y) <= 1.0)
            color = p.x == -4.0 ? GOLD : (p.x == 4.0 ? vec3(0.25,0.58,0.93) : CREAM*0.80);
        else if (d <= 1.0 && abs(p.y) <= 5.0)
            color = abs(p.y) == 2.0 ? GOLD : vec3(0.18,0.43,0.95);
        else return sky;
    } else if (model < 0.33) {
        // A compact relay with gold panels and two aerials.
        if (d <= 2.0 && abs(p.y) <= 2.0) color = p.y < 0.0 ? CREAM : vec3(0.42,0.59,0.76);
        else if (d <= 6.0 && abs(p.y) <= 1.0) color = d == 3.0 ? CREAM : GOLD*0.88;
        else if (d == 2.0 && p.y == -3.0) color = vec3(0.53,0.72,0.94);
        else if (d == 3.0 && p.y == -4.0) color = vec3(1.0,0.54,0.41);
        else return sky;
    } else if (d >= 4.0 && abs(p.y) <= 1.0) {
        color = p.y < 0.0 ? vec3(0.39,0.70,1.00) : vec3(0.12,0.33,0.77);
        if (d == 6.0) color *= 0.53;
    } else if (p.y == 0.0 && d <= 3.0) {
        color = GOLD;
    } else if (d <= 1.0 && abs(p.y) <= 2.0) {
        color = p.y < 0.0 ? CREAM : vec3(0.43,0.55,0.73);
    } else if (p.x == 0.0 && p.y == -3.0) {
        color = vec3(0.79,0.91,1.0);
    } else if (p.y == -4.0 && d <= 1.0) {
        color = mix(vec3(0.42,0.60,0.86), CREAM, smoothstep(0.80,1.0,cos(4.0*time)));
    } else return sky;
    return mix(sky,color,0.83);
}

// Original sprites, 15 by 9, two bits per pixel. Both face right before
// mirroring. A short hull and swept wings distinguish the two fighters.
const int SHIPS[18] = int[18](
    0x14, 0x168, 0x6ab0, 0x1feabe4, 0x2affffaa, 0x1556a4,
    0x2960, 0xa4, 0x14, 0x6a9, 0x1ae90, 0x1aa500,
    0x16f96a5, 0x16aaaaea, 0x1ab5aa5, 0x1aa500, 0x1ae90, 0x6a9);

vec3 fighter(vec3 sky, vec2 p, float time, bool blue, float boost, float bank) {
    if (abs(p.y)>10.0 || p.x>8.0 || p.x< -33.0) return sky;
    p.y -= round(bank*p.x);
    vec3 paint = blue ? vec3(0.16,0.78,1.0) : vec3(1.0,0.32,0.26);
    vec3 hull = blue ? vec3(0.68,0.87,1.0) : vec3(1.0,0.75,0.46);
    if (p.x < -7.0) {
        float lengthJet = 4.0 + boost*17.0 + 3.0*noise1D(floor(time*16.0));
        float f = (-7.0-p.x)/lengthJet;
        if (f > 1.0 || abs(p.y)>floor((1.0-f)*(1.5+boost*1.5))) return sky;
        return mix(sky,mix(CREAM,paint,smoothstep(0.0,0.55,f)),1.0-f*f);
    }
    if (abs(p.y)>4.0 || p.x>7.0) return sky;
    int row = int(p.y)+4+(blue ? 0 : 9);
    int cell = (SHIPS[row] >> (2*(int(p.x)+7))) & 3;
    if (cell == 0) return sky;
    vec3 c = cell == 1 ? paint*0.56 : (cell == 2 ? paint : hull);
    return mix(sky,c,0.93);
}

vec2 flight(vec2 size, float t, float seed, bool winner) {
    float side = winner ? 0.0 : 3.7;
    float phase = TAU*noise1D(seed+side);
    float speed = 1.16 + 0.41*noise1D(seed+side+0.5);
    float enter = 1.0 - pow(1.0-clamp(t/2.8,0.0,1.0),2.0);
    float x = mix(-0.12,0.30,enter) + 0.068*sin(t*speed + phase);
    float y = 0.318 + 0.090*sin(t*speed*1.32 + phase);
    if (winner) {
        float dash = clamp((t-7.42)/1.72,0.0,1.0);
        x += dash*dash;
        y = mix(y,0.15,dash*dash);
    }
    return size * vec2(winner ? x : 1.0-x,y);
}

// A small impact flare followed by tumbling pieces of the losing hull.
vec3 debris(vec3 sky, vec2 p, float age, float seed, bool blue) {
    if (age<0.0 || age>1.50 || abs(p.x)>33.0 || abs(p.y)>33.0) return sky;
    float fade = 1.0-smoothstep(0.35,1.45,age);
    float blast = 1.0-smoothstep(0.06,0.49,age);
    float r = length(p);
    if (blast>0.0) {
        float edge = 4.0 * hash2(floor(p/2.0)+floor(age*14.0));
        if (r < 5.0 + age*19.0 - edge || (r < 14.0*blast && min(abs(p.x),abs(p.y))<1.0))
            return mix(sky,mix(CREAM,vec3(1.0,0.30,0.08),smoothstep(0.0,9.5,r+edge)),blast);
    }
    vec3 hull = blue ? vec3(0.32,0.77,1.0) : vec3(1.0,0.42,0.31);
    for (int i=0; i<8; i++) {
        float n = seed+float(i)*2.3;
        float angle = TAU*(float(i)+noise1D(n)*0.5)/8.0;
        vec2 dir = vec2(cos(angle),sin(angle));
        vec2 v = dir*(8.0+16.0*noise1D(n+1.2));
        vec2 q = abs(p-round(v*age + vec2(0.0,4.0*age*age)));
        bool longPiece = i<3;
        if (longPiece && mod(floor(age*8.0+float(i)),2.0)==0.0) q=q.yx;
        if (q.y==0.0 && q.x<=(longPiece ? 2.0 : 0.0))
            return mix(sky,longPiece ? hull : GOLD,fade);
    }
    return sky;
}

vec3 dogfight(vec3 sky, vec2 pos, vec2 size, float t, float seed) {
    if (t < 0.0 || t > 9.15) return sky;
    if (noise1D(seed+4.4) < 0.5) pos.x = size.x-pos.x;
    bool blueWins = noise1D(seed+0.35) > 0.5;
    vec2 a = flight(size,t,seed,true);
    vec2 b = flight(size,min(t,6.95),seed,false);
    float boost = smoothstep(7.20,7.80,t);
    float bankA = clamp((flight(size,t+0.1,seed,true).y-a.y)*0.19,-0.28,0.28);
    sky = fighter(sky,round(pos-a),t,blueWins,boost,bankA);
    if (t < 6.95) {
        float bankB = clamp((flight(size,t+0.1,seed,false).y-b.y)*0.19,-0.28,0.28);
        sky = fighter(sky,round(pos-b)*vec2(-1.0,1.0),t+0.21,!blueWins,0.0,bankB);
    } else {
        sky = debris(sky,round(pos-b),t-6.95,seed,!blueWins);
    }

    // Lock in the muzzle and intercept positions at firing time so bolts
    // travel in straight lines. The fifth shot hits as the wreck breaks up.
    if (t < 2.0 || t >= 6.95) return sky;
    float salvo = floor((t-2.0)/1.10);
    float start = 2.0 + 1.10*salvo;
    bool fromA = mod(salvo,2.0) == 0.0;
    vec2 origin = flight(size,start,seed,fromA);
    vec2 target = flight(size,start+0.55,seed,!fromA);
    origin.x += fromA ? 7.0 : -7.0;
    if (salvo < 4.0) target.y += target.y < 0.32*size.y ? 9.0 : -9.0;
    float travel = (t-start)/0.55;
    vec2 delta = target-origin;
    vec2 path = delta / max(1.0,length(delta));
    vec2 offset = pos-(origin + travel*delta);
    float back = -dot(offset,path);
    float side = abs(dot(offset,vec2(-path.y,path.x)));
    if (side<0.91 && back>=0.0 && back<8.0) {
        vec3 laser = fromA == blueWins ? vec3(0.20,0.98,1.0) : vec3(1.0,0.29,0.24);
        return mix(sky,back<2.0 ? CREAM : laser,1.0-back*0.075);
    }
    return sky;
}

// A small meteor shower sometimes passes through an otherwise quiet gap.
vec3 meteors(vec3 sky, vec2 pos, vec2 size, float t, float seed) {
    if (t<0.0 || t>4.0) return sky;
    float index = floor(t);
    float u = fract(t);
    float x = size.x * (0.12 + noise1D(index+seed)*0.65);
    vec2 run = vec2(size.x*0.23, size.y*0.26);
    vec2 p = pos-vec2(x,size.y*0.17)-u*run;
    vec2 dir = run/length(run);
    float back = -dot(dir,p);
    float side = abs(dot(vec2(-dir.y, dir.x),p));
    if (side>0.71 || back<0.0 || back>22.0) return sky;
    return mix(sky,vec3(0.87,0.92,1.0),sin(3.14159*u)*(1.0-back/22.0));
}

// Sweep a white nucleus, straight ion tail and curved dust fan across the sky.
vec3 comet(vec3 sky, vec2 p, vec2 size, float u, float seed) {
    if (noise1D(seed)>0.5) p.x = floor(size.x)-p.x;
    float x = mix(-8.0,size.x+74.0,u);
    float y = size.y*(0.31-0.15*u+0.042*sin(u*TAU+seed));
    vec2 q = p-round(vec2(x,y));
    if (q.x>8.0 || q.x< -74.0) return sky;
    float d = max(0.0,-q.x);
    float haze = 0.45*exp2(-0.09*dot(q,q));
    if (q.x<=0.0) {
        float tail = 1.0-d/74.0;
        float ion = abs(q.y-round(d*0.16));
        float dust = abs(q.y-round(d*0.19+d*d*0.0026));
        sky += SPARK_MINT*exp2(-ion/(0.84+0.045*d))*tail*0.80;
        sky += SPARK_BLUE*exp2(-dust/(1.0+0.076*d))*tail*(0.44+0.42*hash2(p+floor(20.0*u)));
    }
    return sky + SPARK_MINT*haze + CREAM*glint(q,0.9);
}

vec3 planet(vec3 sky, vec2 p, vec2 size, float u, float seed) {
    // Rings pass behind the north limb and in front of the southern one.
    vec2 center = vec2(size.x*(0.25+0.46*noise1D(seed)) + 22.0*(u-0.5),
                       size.y*(0.24+0.07*noise1D(seed+3.0)) - 4.0*sin(u*3.14159));
    vec2 q = p-round(center);
    if (abs(q.x)>28.0 || abs(q.y)>18.0) return sky;
    float tilt = noise1D(seed+1.2)<0.5 ? -0.32 : 0.32;
    vec2 r = mat2(1.0,tilt,-tilt,1.0)*q;
    float ringDist = length(r*vec2(1.0,3.7));
    float radius = length(r);
    vec3 ink = sky + SPARK_LAVENDER*0.15*exp2(-abs(radius-10.0)*0.5);
    if (radius<=10.0) {
        float z = sqrt(max(0.0,100.0-dot(r,r)));
        float shade = clamp(0.5+0.052*(-r.x-r.y+z*0.6),0.13,1.0);
        float belts = 0.5+0.5*cos(floor(r.y+0.5*sin(r.x*0.2+u*TAU))*1.34);
        ink = mix(SPARK_LAVENDER,SPARK_GOLD,0.28+belts*0.55)*shade;
    }
    if ((r.y>=0.0 || radius>10.0) && ringDist>=14.0 && ringDist<25.0) {
        if (ringDist<20.5) ink = mix(ink,CREAM,0.74);
        else if (ringDist>22.0) ink = mix(ink,SPARK_LAVENDER,0.65);
    }
    vec2 moon = round(vec2(25.0*cos(TAU*u),12.0*sin(TAU*u)));
    if (length(q-moon)<1.6) ink = SPARK_MINT;
    return mix(sky,ink,smoothstep(0.0,0.16,u)*(1.0-smoothstep(0.84,1.0,u)));
}

vec3 saucer(vec3 sky, vec2 p, vec2 size, float u, float seed) {
    if (noise1D(seed+0.2)<0.5) p.x = floor(size.x)-p.x;
    float stopX = size.x*(0.33+0.34*noise1D(seed));
    float x = mix(-18.0,stopX,1.0-pow(1.0-min(1.0,u/0.33),3.0))
              + (size.x+18.0-stopX)*pow(max(0.0,(u-0.70)/0.30),2.0);
    vec2 q = p-round(vec2(x,0.215*size.y + 3.0*sin(TAU*3.0*u)));
    float dx = abs(q.x);
    if (dx>20.0) return sky;
    if (q.y>3.0 && q.y<53.0) {
        float scan = smoothstep(0.31,0.39,u)*(1.0-smoothstep(0.61,0.69,u));
        float beam = 1.0-smoothstep(0.72,1.0,dx/(2.0+0.30*q.y));
        sky += SPARK_MINT*beam*scan*(1.0-q.y/53.0)*(0.36+0.12*cos(q.y-u*156.0));
    }
    if (q.y< -1.0 && length(q*vec2(0.88,1.0))<6.5)
        return mix(SPARK_BLUE,SPARK_MINT,0.35-0.085*q.y);
    if (dx<=12.0-2.0*abs(q.y) && abs(q.y)<=2.0) {
        if (q.y==0.0 && mod(q.x+floor(u*43.0),4.0)==0.0) return SPARK_PINK;
        return q.y==-1.0 ? CREAM : COOL_LAMP*(0.68-0.16*q.y);
    }
    return q.y==3.0 && dx<4.0 ? SPARK_MINT : sky;
}

bool enabledOrbit(int kind) {
    if (kind==SPACE_SATELLITE) return SATELLITES;
    if (kind==SPACE_DOGFIGHT) return DOGFIGHTS;
    if (kind==SPACE_METEORS) return METEORS;
    if (kind==SPACE_COMET) return COMETS;
    if (kind==SPACE_PLANET) return PLANETS;
    return SAUCERS;
}

float orbitDuration(int kind) {
    if (kind==SPACE_SATELLITE) return SATELLITE_SECONDS;
    if (kind==SPACE_DOGFIGHT) return DOGFIGHT_SECONDS;
    if (kind==SPACE_METEORS) return METEORS_SECONDS;
    if (kind==SPACE_COMET) return COMET_SECONDS;
    if (kind==SPACE_PLANET) return PLANET_SECONDS;
    return UFO_SECONDS;
}

vec3 spaceEvent(vec3 sky, vec2 coord, float time, int cue, float age, float seed) {
    int kind = cue;
    if (cue<SPACE_SATELLITE) {
        if (SPACE_EFFECT<0) return sky;
        // Two independent passes per cycle. Scale short cycles to fit.
        float interval = ORBIT_INTERVAL*0.5;
        float slot = floor(time/interval);
        float tab = sceneSeed()+17.8;
        kind = SPACE_EFFECT==0 ? SPACE_SATELLITE+shuffleSix(slot,tab) : SPACE_EFFECT;
        if (!enabledOrbit(kind)) return sky;
        seed = tab+slot*7.61;
        float duration = orbitDuration(kind);
        float span = min(duration,0.90*interval);
        float start = (interval-span)*(0.15+0.70*noise1D(seed+8.0));
        age = (mod(time,interval)-start)*duration/span;
    }
    float u = age/orbitDuration(kind);
    if (u<0.0 || u>=1.0) return sky;
    if (kind==SPACE_SATELLITE) return satellite(sky,coord,age,seed);
    float block = max(1.0,round(min(iResolution.x/366.0,iResolution.y/246.0)));
    vec2 size = iResolution.xy/block;
    vec2 pos = floor(coord/block);
    if (kind==SPACE_DOGFIGHT) return dogfight(sky,pos,size,age,seed);
    if (kind==SPACE_METEORS) return meteors(sky,pos,size,age,seed);
    if (kind==SPACE_COMET) return comet(sky,pos,size,u,seed);
    if (kind==SPACE_PLANET) return planet(sky,pos,size,u,seed);
    return saucer(sky,pos,size,u,seed);
}

vec4 fireworks(vec2 pixel, vec2 size, float clockTime) {
    // Anchor rockets to the same city grid even in tall, narrow splits.
    float cityHeight = min(size.y, size.x * (240.0/206.0));
    pixel.y -= floor(size.y-cityHeight);
    size.y = cityHeight;
    vec4 sparks;
    if (clockTime < 2.0 * STAGGER + ASCENT + BLOOM) {
        sparks  = firework(pixel, size, vec2(0.193, 0.694), clockTime, 0.115, 1.0, 0.0);
        sparks += firework(pixel, size, vec2(0.795, 0.716), clockTime - STAGGER, 0.107, 2.0, 1.0);
        sparks += firework(pixel, size, vec2(0.494, 0.668), clockTime - 2.0 * STAGGER, 0.131, 3.0, 2.0);
        sparks *= INTRO_LIGHT;
    } else {
        // One jittered launch per time slot. Switching tabs never resets iTime.
        float slot = floor((clockTime + 1.0) / INTERVAL);
        float age = clockTime - slot * INTERVAL + 1.0 - 2.0 * noise1D(slot);
        if (slot < 1.0 || age < 0.0 || age >= ASCENT + BLOOM || AMBIENT_LIGHT <= 0.0) return vec4(0.0);
        vec2 target = vec2(0.15 + 0.70 * noise1D(slot + 4.0),
                           0.658 + 0.102 * noise1D(slot + 9.0));
        float radius = 0.071 + 0.038 * noise1D(slot + 2.0);
        sparks = AMBIENT_LIGHT * firework(pixel, size, target, age, radius, slot + 7.0, slot + 2.0);
    }
    return sparks;
}

// Measure coverage from the unmodified terminal texture. Alpha separates
// ink on macOS glass. On opaque backgrounds compare with the paper color.
float inkAt(vec2 uv, vec4 paper) {
    vec4 s = textureLod(iChannel0, uv, 0.0);
    if (paper.a < 0.001) return s.a;
    return clamp(2.5 * length(s.rgb - paper.rgb), 0.0, 1.0);
}

// Ghostty filters linearly. Half-pixel offsets average neighboring texels,
// so the dark backing fades across the gaps between strokes.
float shadowQuarter(vec2 uv, vec2 stepUV, vec4 paper) {
    // Four filtered samples cover the first two pixels beside each stroke.
    if (FAST_SHADOW) return 4.5*inkAt(uv + 1.25*stepUV, paper);
    float closeInk = inkAt(uv + 0.65*stepUV, paper);
    float outerInk = inkAt(uv + vec2(0.85,2.50)*stepUV, paper)
                   + inkAt(uv + vec2(2.50,0.85)*stepUV, paper);
    return 1.9*closeInk + 0.87*outerInk;
}

float textShadow(vec2 fragCoord, vec4 paper) {
    vec2 dx = 1.0 / iResolution.xy;
    vec2 uv = fragCoord*dx;
    dx *= TEXT_RADIUS;
    vec2 other = vec2(-dx.x,dx.y);
    float coverage = shadowQuarter(uv,dx,paper) + shadowQuarter(uv,-dx,paper)
                   + shadowQuarter(uv,other,paper) + shadowQuarter(uv,-other,paper);
    return 1.0 - exp2(-1.65 * coverage);
}

// Mirror only the original terminal texture across the waterline. Preserve
// the text's scale and hue. A small lateral ripple grows toward the viewer.
vec3 reflectedText(vec3 waterColor, vec2 coord, float scale, float t, vec2 bend) {
    float edge = iResolution.y-WATER_HEIGHT/scale;
    float depth = (coord.y-edge)*scale/WATER_HEIGHT;
    float wave = hash2(vec2(floor((coord.y-edge)*scale),floor(3.0*t*(REAL_WATER ? WAVE_SPEED : 1.0))));
    float shift = REAL_WATER ? bend.x*0.45 : (wave-0.5)*(0.4+2.4*depth);
    vec2 samplePos = vec2(coord.x+shift/scale,2.0*edge-coord.y);
    if (samplePos.x<0.0 || samplePos.x>=iResolution.x) return waterColor;
    vec4 s = textureLod(iChannel0, samplePos/iResolution.xy, 0.0);
    vec3 ink = max(vec3(0.0), s.rgb - iBackgroundColor*s.a);
    float strength = TEXT_REFLECTION*(1.0-0.73*depth)*(0.70+0.30*wave);
    return waterColor + ink*vec3(0.80,0.92,1.0)*strength;
}

// The event command sends a short-lived cue to this surface's palette.
// Time travels with the cue, so an Eco tab redraws just for that one show.
int eventCue(out float age, out float seed) {
    age = 0.0;
    seed = 0.0;
    int kind = readValue(iPalette[72],ivec3(91,171,131))-432;
    if (kind<1 || kind>SPACE_UFO || kind==CITY_OFF) return 0;
    int lo = readValue(iPalette[74],ivec3(91,171,211));
    int hi = readValue(iPalette[77],ivec3(91,211,91))-448;
    if (lo<0 || hi<0 || hi>6) return 0;
    age = float(hi*512+lo)*0.01;
    seed = float(readValue(iPalette[73],ivec3(91,171,171)));
    return kind;
}

vec3 cityEvent(vec3 scene, vec2 coord, vec2 town, float width, float scale,
               vec2 bend, float t, int cue, float age, float seed) {
    bool manual = cue>0 && cue<=CITY_FIREWORKS;
    int kind = manual ? cue : CITY_EFFECT;
    if (kind==CITY_OFF) return scene;
    float duration = manual ? min(15.0,CITY_SECONDS) : CITY_SECONDS;
    if (!manual && kind!=CITY_FIREWORKS) {
        float slot = floor(t/duration);
        float tab = sceneSeed();
        if (kind==CITY_RANDOM) kind = CITY_AURORA+shuffleSix(slot,tab);
        seed = tab+slot*5.71;
        age = mod(t,duration);
    }
    if (coord.y<0.5*iResolution.y && kind!=CITY_SEARCHLIGHTS && kind!=CITY_AURORA) return scene;
    bool reflection = town.y<0.0;
    float wave = hash2(vec2(floor(town.x/6.0)+floor(t*3.0),town.y));
    float d = -town.y/WATER_HEIGHT;
    vec2 pos = town;
    if (reflection) {
        pos.x += round(REAL_WATER ? bend.x : 7.0*(wave-0.5));
        pos.y = floor(18.0+80.0*d+(wave-0.5)*7.0);
    }
    vec3 result;
    if (kind==CITY_FIREWORKS) {
        float block = max(1.0, round(min(iResolution.x,iResolution.y)/GRID));
        vec2 screen = iResolution.xy / block;
        vec2 pixel = floor(coord/block);
        // Keep the old launch sites the same distance above the roofs.
        pixel.y += round((WATER_HEIGHT-14.0)/(scale*block));
        if (reflection) pixel = floor(vec2(pos.x/(scale*block),screen.y-(pos.y+14.0)/(scale*block)));
        vec4 burst = fireworks(pixel,screen,manual ? age : t);
        result = burst.rgb + scene*(1.0-burst.a);
    } else {
        result = cityShow(scene,pos,width,age,duration,kind,seed);
    }
    float mirror = REAL_WATER ? 0.48*min(1.5,REFLECTIONS) : 0.47;
    return reflection ? mix(scene,result,mirror*(0.52+0.48*wave)) : result;
}

// A failed command gets a separate pair of palette slots. A red rocket
// blooms into a circled X without replacing a manually requested effect.
vec3 failureFirework(vec3 scene, vec2 coord) {
    if (!LIVE_DATA) return scene;
    int marker = readValue(iPalette[79],ivec3(91,211,171)) - 480;
    if (marker < 0 || marker > 31) return scene;
    int tick = readValue(iPalette[78],ivec3(91,211,131));
    if (tick < 0 || tick >= 220) return scene;

    float t = float(tick)*0.01;
    float seed = float(marker);
    float block = max(1.0,round(min(iResolution.x,iResolution.y)/260.0));
    vec2 size = iResolution.xy/block;
    float radius = min(size.x,size.y)*0.12;
    vec2 center = vec2(size.x*(0.41+0.18*noise1D(seed)),size.y*0.425);
    vec2 p = floor(coord/block) - floor(center);
    vec3 red = vec3(1.0,0.035,0.065);
    if (t < 0.40) {
        float u = 1.0-t/0.40;
        float dy = p.y-round(size.y*0.45*u*(0.4+0.6*u));
        float dx = p.x-round(0.09*p.y);
        if (abs(dx)>1.0 || dy < -1.0 || dy>14.0) return scene;
        float spark = dy <= 1.0 ? glint(vec2(dx,dy),0.9)
                                 : (dx==0.0 ? (1.0-dy/15.0) : 0.0);
        return mix(scene,dy<=1.0 ? CREAM : red,spark);
    }
    float age = (t-0.40)/1.80;
    p.y -= round(radius*0.45*age*age);
    float d = length(p);
    if (d > 1.65*radius+3.0) return scene;
    float r = radius*(1.0-exp2(-17.0*age));
    float edge = abs(d-r);
    float crossDist = max(abs(abs(p.x)-abs(p.y))*0.7071,d-0.72*r);
    float line = min(edge,crossDist);
    float spark = hash2(p+seed+floor(14.0*age));
    float core = 1.0-smoothstep(0.55,1.65,line);
    float glow = exp2(-0.85*line);
    float fading = 1.0-smoothstep(0.52,1.0,age+0.14*spark);
    vec3 color = mix(red,vec3(1.0,0.49,0.27),0.43*step(0.82,spark));
    vec3 result = scene + fading*(color*core+red*0.52*glow);
    vec4 embers = ring(p,age,radius*1.35,36.0,seed+3.0,red);
    return result + embers.rgb*0.72;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec4 src = texture(iChannel0, fragCoord / iResolution.xy);
    fragColor = src;
    // Protect lettering (including its antialiased edges), selection, cursor,
    // and apps with explicit background colors. Allow glass and the default opaque background.
    if (src.a > 0.001 && (src.a < 0.90 || length(src.rgb-src.a*iBackgroundColor) > 0.013)) return;

    float t = ECO ? 0.0 : floor(iTime * FPS) / FPS;
    float scale = max(240.0 / iResolution.y, 206.0 / iResolution.x);
    float width = iResolution.x * scale;
    vec2 town = floor(vec2(fragCoord.x, iResolution.y-fragCoord.y)*scale - vec2(0.0,WATER_HEIGHT));
    float height = 1.0 - fragCoord.y/iResolution.y;
    // Palette 116 carries the fractional solar angle through twilight.
    // Default/unseeded colors are outside 0..255 and leave a night scene.
    int sampleLight = readValue(iPalette[116], ivec3(131,211,211));
    float daylight = sampleLight < 0 || sampleLight > 255 ? 0.0
                   : smoothstep(0.0, 255.0, float(sampleLight));
    daylight *= HORIZON_GLOW;
    vec3 scene;
    vec2 bend = vec2(0.0);
    if (town.y < 0.0) {
        if (REAL_WATER) {
            vec2 surface = vec2(fragCoord.x,iResolution.y-fragCoord.y)*scale;
            scene = water(surface, width, ECO ? 0.0 : iTime, daylight, bend);
        } else scene = harbor(vec2(town.x,town.y*14.0/WATER_HEIGHT), t, daylight);
    } else {
        scene = skyline(town, width, t);
    }

    bool isSky = scene.r < 0.0;
    if (isSky) scene = nightSky(town, height, t, daylight);
    else scene *= CITY_LIGHT;

    float cueAge, cueSeed;
    int cue = eventCue(cueAge,cueSeed);
    if (iFocus>0 && height<=SKY_REACH && (isSky || town.y<0.0)
        && (!ECO || (cue>0 && cue<=CITY_FIREWORKS)))
        scene = cityEvent(scene,fragCoord,town,width,scale,bend,t,cue,cueAge,cueSeed);
    if (iFocus>0 && height>0.5 && iResolution.y>80.0 && (!ECO || cue>=SPACE_SATELLITE))
        scene = spaceEvent(scene,fragCoord,iTime,cue,cueAge,cueSeed);
    scene = failureFirework(scene,fragCoord);
    if (isSky) scene = almanac(scene,fragCoord);
    if (town.y<0.0 && TEXT_REFLECTION>0.0)
        scene = reflectedText(scene,fragCoord,scale,t,bend);
    fragColor = light(clamp(scene, 0.0, 1.0), SKY_OPACITY) + src * (1.0 - SKY_OPACITY);
    // Only background pixels reach here. Darken even the sun and the clock
    // behind text, leaving the lettering and open parts of the scene alone.
    if (TEXT_SHADOW > 0.0 || TEXT_GLOW > 0.0) {
        float mask = textShadow(fragCoord, src);
        fragColor = mix(fragColor, vec4(SHADOW_COLOR,1.0), TEXT_SHADOW*mask);
        // A colored rim on the outside, with the dark edge still next to ink.
        float rim = 4.0*mask*(1.0-mask);
        fragColor = mix(fragColor, vec4(GLOW_COLOR,1.0), TEXT_GLOW*rim);
    }
}
