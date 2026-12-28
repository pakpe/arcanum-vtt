shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D fondo : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D mapa_fondo : repeat_disable, filter_linear;
uniform vec4 luces[24];
uniform vec4 tonos[24];
uniform vec4 muros[64];
uniform vec2 ojos[24];
uniform int n_luces;
uniform int n_ojos;
uniform int n_muros;
uniform vec2 tam;
uniform float paso;
uniform float vista;
uniform float oscura;
uniform float ambiente;
uniform float opacidad;
uniform bool animar;
uniform bool fondo_atenuado;
uniform bool fondo_visible;
uniform bool vision_dinamica;

float cruz(vec2 a, vec2 b) {
	return a.x*b.y-a.y*b.x;
}

bool libre(vec2 a,vec2 b) {
	for (int j=0; j<n_muros; j++) {
		vec2 s = muros[j].zw-muros[j].xy;
		vec2 v = muros[j].xy-a;
		float den = cruz(b-a,s);
		if (abs(den)<0.00001) continue;
		float t = cruz(v,s)/den;
		float u = cruz(v,b-a)/den;
		if (t>0.0001 && t<1.0 && u>=0.0 && u<=1.0) return false;
	}
	return true;
}

void fragment() {
	vec2 p = UV*tam;
	vec3 base = texture(fondo,SCREEN_UV).rgb;
	float manual = 1.0-texture(TEXTURE,UV).a;
	vec3 mapa_oculto = (fondo_visible ? texture(mapa_fondo,UV).rgb : vec3(0.0627,0.098,0.137))*0.30;
	float dist = 10000.0;
	for(int j=0;j<n_ojos;j++) {
		float d = length(p-ojos[j])/paso;
		if(d<min(dist,vista) && libre(ojos[j],p)) dist=d;
	}
	float alcance = 1.0-smoothstep(vista*0.91,vista,dist);
	float nocturna = 1.0-smoothstep(oscura*0.82,oscura,dist);
	float iluminada = step(0.75,ambiente);
	vec3 luz = vec3(0.0);
	vec3 brillo = vec3(0.0);
	if (manual>0.0 || alcance>0.0 || opacidad<1.0) {
		for(int i=0;i<n_luces;i++) {
			vec2 delta = p-luces[i].xy;
			float d = length(delta)/luces[i].z;
			if (d>=1.0 || !libre(luces[i].xy,p)) continue;
			vec3 tinte = tonos[i].rgb;
			float tiempo = animar ? TIME : 0.0;
			float fase = tiempo*5.0+float(i)*29.7;
			bool fuego = tonos[i].w==0.0 || tonos[i].w==2.0 || tonos[i].w==6.0 || tonos[i].w==7.0;
			float pulso = fuego ? 1.0+0.065*sin(fase*1.9)+0.04*sin(fase*4.3) : 1.0+0.025*sin(fase*0.4);
			float borde = 1.0-smoothstep(0.77,1.0,d);
			iluminada = max(iluminada,borde);
			float energia = luces[i].w * pulso * borde;
			luz += tinte * energia * 1.55/(1.0+6.0*d*d);
			vec2 q = delta/max(0.001,min(paso*0.16,luces[i].z*0.2));
			if(fuego) {
				float angulo = atan(q.y,q.x+0.00001);
				q *= (1.0+0.12*sin(5.0*angulo+fase)+0.08*cos(7.0*angulo-fase*1.3))/pulso;
			}
			float r = length(q);
			brillo += energia*(tinte*(0.13*exp(-d*5.0)+1.5*exp(-r*r*2.0))+vec3(1.0)*exp(-r*r*7.0));
		}
	}
	float visible = max(manual,alcance*max(nocturna,iluminada));
	// En la proyección pública la visión nunca atraviesa la niebla persistente.
	if (fondo_atenuado) visible = manual;
	vec3 noche = mix(vec3(0.17,0.22,0.34),vec3(1.0),ambiente);
	// Comprimir altas luces antes del halo para conservar la textura en mapas claros.
	vec3 color = base*(noche+1.1*(1.0-exp(-luz))) + brillo;
	vec3 exceso = max(color-0.72,vec3(0.0));
	color = min(color,vec3(0.72))+0.28*(1.0-exp(-exceso/0.28));
	float gris = dot(base,vec3(0.299,0.587,0.114));
	color = mix(color,vec3(0.65,0.83,1.0)*gris*0.9,0.72*nocturna*(1.0-iluminada));
	// El tratamiento de luz es el mismo para el máster y los jugadores.
	vec3 secreto = (base*0.88+brillo*0.55)*(1.0-opacidad);
	if (fondo_atenuado && !vision_dinamica) {
		COLOR = vec4(mix(mapa_oculto,base,manual),1.0);
	} else {
		COLOR = vec4(mix(fondo_atenuado ? mapa_oculto : secreto,color,visible),1.0);
	}
}
