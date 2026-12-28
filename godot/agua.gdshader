shader_type canvas_item;
render_mode unshaded;
uniform sampler2D mascara : filter_linear;
uniform sampler2D superficies : source_color, filter_linear;
uniform float aspecto = 1.0;

vec2 azar(vec2 p) {
	return fract(sin(vec2(dot(p,vec2(127.1,311.7)),dot(p,vec2(269.5,183.3))))*43758.5453);
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f*f*(3.0-2.0*f);
	float a = azar(i).x;
	float b = azar(i+vec2(1.0,0.0)).x;
	float c = azar(i+vec2(0.0,1.0)).x;
	float d = azar(i+vec2(1.0,1.0)).x;
	return mix(mix(a,b,u.x),mix(c,d,u.x),u.y);
}

float ondas_celulares(vec2 p) {
	vec2 celda = floor(p);
	vec2 f = fract(p);
	float primero = 2.0;
	float segundo = 2.0;
	for (int y=-1; y<=1; y++) {
		for (int x=-1; x<=1; x++) {
			vec2 vecino = vec2(float(x),float(y));
			vec2 punto = azar(celda+vecino);
			punto = 0.5 + 0.38*sin(TIME*0.32 + 6.28318*punto);
			float d = length(vecino+punto-f);
			if (d<primero) { segundo=primero; primero=d; }
			else if (d<segundo) { segundo=d; }
		}
	}
	return 1.0-smoothstep(0.015,0.085,segundo-primero);
}

vec3 superficie(vec2 uv,float estilo) {
	vec2 celda = fract(uv);
	vec2 atlas_px = vec2(38.0+estilo*541.0,106.0)+celda*vec2(472.0,476.0);
	return texture(superficies,atlas_px/vec2(2172.0,724.0)).rgb;
}

void fragment() {
	vec4 muestra = texture(mascara,UV);
	float estilo = floor(muestra.r*3.0+0.5);
	float velocidad = estilo<0.5 ? 0.11 : (estilo<1.5 ? 0.28 : (estilo<2.5 ? 0.75 : 0.48));
	vec2 p = UV*vec2(aspecto,1.0);
	vec2 flujo = vec2(TIME*velocidad*0.25,TIME*velocidad*0.08);
	float profundidad = ruido(p*13.0-flujo*0.4)*0.65 + ruido(p*29.0+flujo)*0.35;
	vec2 deformacion = vec2(ruido(p*9.0+flujo),ruido(p*9.0-flujo+12.4))-0.5;
	vec2 ondas = p*32.0 + deformacion*1.5 - flujo;
	if (estilo>1.5 && estilo<2.5) ondas.y *= 1.9;
	float reflejo = ondas_celulares(ondas);
	float detalle = ondas_celulares(p*55.0-deformacion*1.2+flujo*0.6);
	float espuma = estilo<1.5 ? 0.0 : smoothstep(0.7,0.95,ruido(p*17.0-flujo*1.7))*reflejo*(estilo<2.5 ? 0.35 : 0.23);
	vec3 oscuro = estilo>2.5 ? vec3(0.015,0.075,0.12) : vec3(0.018,0.12,0.14);
	vec3 claro = estilo>2.5 ? vec3(0.07,0.25,0.29) : vec3(0.08,0.31,0.29);
	vec3 color = mix(oscuro,claro,0.2+profundidad*0.65);
	vec2 coordenadas = p*2.4 + deformacion*0.035-flujo*0.09;
	vec3 textura_a = superficie(coordenadas,estilo);
	vec3 textura_b = superficie(coordenadas+vec2(0.5),estilo);
	float mezcla = smoothstep(0.1,0.48,max(abs(fract(coordenadas.x)-0.5),abs(fract(coordenadas.y)-0.5)));
	color = mix(color,mix(textura_a,textura_b,mezcla),0.88);
	color += vec3(0.18,0.29,0.27)*(reflejo*0.14+detalle*0.06);
	color += vec3(0.62,0.69,0.62)*espuma*0.35;
	COLOR = vec4(color,muestra.a*0.94);
}
