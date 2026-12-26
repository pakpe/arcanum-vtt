shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform int tipo;
uniform float reloj;

float aleatorio(vec2 p) {
	vec3 q=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float ruido(vec2 p) {
	vec2 i=floor(p), f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(aleatorio(i),aleatorio(i+vec2(1,0)),f.x),
		mix(aleatorio(i+vec2(0,1)),aleatorio(i+vec2(1)),f.x),f.y);
}
float nubes(vec2 p) {
	mat2 rot=mat2(vec2(1.67,1.18),vec2(-1.18,1.67));
	float n=0.;
	float peso=.55;
	for(int j=0;j<5;j++) {
		n+=peso*ruido(p);
		p=rot*p+vec2(13.7,2.1);
		peso*=.48;
	}
	return n;
}
float destello(vec2 q) {
	q=abs(q);
	return exp(-length(q)*18.)+exp(-min(q.x,q.y)*110.-max(q.x,q.y)*7.);
}
float linea(float d,float w) {
	return 1.-smoothstep(w,w+.007,abs(d));
}
float cristal(vec2 q) {
	float a=abs(mod(atan(q.y,q.x)+.5236,1.0472)-.5236);
	vec2 p=length(q)*vec2(cos(a),sin(a));
	float ramas=min(abs(p.x-p.y-.12),abs(p.x-p.y-.23));
	return max(linea(p.y,.021),linea(ramas,.017)*(1.-smoothstep(.075,.116,p.y)))*(1.-smoothstep(.31,.35,p.x));
}
void fragment(){
	vec2 uv=UV;
	vec2 p=(uv-.5)*2.;
	float r=length(p);
	float a=atan(p.y,p.x);
	float t=reloj;
	float borde=1.-smoothstep(.72,1.,r);
	vec3 color=vec3(0.);
	float op=0.;
	// Campo en el plano del mapa. La convección converge desde todos los lados.
	vec2 radial=p/max(.001,r);
	vec2 tangente=vec2(-radial.y,radial.x);
	vec2 vaiven=vec2(sin(t*.69),cos(t*.57));
	if(tipo==0){
		float giro=.28*sin(t*1.15+r*5.)+.16*cos(t*.73-r*4.);
		vec2 disco=mat2(vec2(cos(giro),sin(giro)),vec2(-sin(giro),cos(giro)))*p;
		vec2 flujo=disco*(3.7+.38*sin(t*1.7+r*6.));
		float v=nubes(flujo+.55*vaiven);
		float remolino=nubes(flujo*1.5+vec2(v,-v)*1.9+vaiven.yx*.38);
		float pulso=.5+.5*sin(18.*r+4.*t+v*9.);
		float rescoldo=nubes(disco*9.+vec2(remolino,v)*2.2);
		float calor=clamp(1.06*v+.76*remolino+.36*rescoldo+.17*pulso-.52-.44*r*r,0.,1.);
		color=mix(vec3(.26,.012,.002),vec3(1.,.13,.005),smoothstep(.06,.42,calor));
		color=mix(color,vec3(1.,.62,.025),smoothstep(.37,.72,calor));
		color=mix(color,vec3(1.,.99,.74),smoothstep(.68,.94,calor));
		op=smoothstep(.07,.48,calor)*(.74+.26*remolino);
		// Chispas radiales que se alejan del núcleo y se apagan.
		float sector=floor((a+3.14159)*7.);
		float semilla=aleatorio(vec2(sector,1.));
		float edad=fract(t*(.46+.5*semilla)+semilla*13.);
		float ang=(sector+.22+.56*semilla+.13*sin(edad*5.))/7.-3.14159;
		vec2 q=p-vec2(cos(ang),sin(ang))*(.18+.81*edad);
		float chispa=exp(-length(vec2(dot(q,radial)*.55,dot(q,tangente)))*102.)*sin(edad*3.14159);
		color+=vec3(1.,.9,.5)*chispa*3.;
		op=max(op,chispa*3.);
	}else if(tipo==1){
		// Vetas de hielo, cristales hexagonales y copos en dos planos.
		float hielo=nubes(p*4.+.11*vaiven)+.045*sin(20.*r-2.*t);
		float veta=linea(hielo-.51,.014);
		color=mix(vec3(.10,.43,.68),vec3(.65,.94,1.),hielo)+veta*.3;
		op=.30+hielo*.48+veta*.12;
		for(int i=0;i<2;i++){
			vec2 cel=p*(2.3+float(i)*2.)+.16*vaiven+.09*tangente*sin(7.*r-t);
			float semilla=aleatorio(floor(cel));
			vec2 q=fract(cel)-.5+.23*(vec2(semilla,aleatorio(floor(cel)+3.))-.5);
			float giro=t*(semilla-.5)+semilla*6.;
			q=mat2(vec2(cos(giro),sin(giro)),vec2(-sin(giro),cos(giro)))*q;
			float copo=cristal(q*(.96+semilla*.9))*smoothstep(.12,.52,semilla);
			color+=vec3(.75,.9,1.)*copo;
			op+=copo;
		}
	}else if(tipo==2){
		float gas=nubes(p*2.3+.45*vaiven);
		float vapor=nubes(p*(3.+gas)+vaiven.yx*.4+tangente*r*.24*sin(t));
		color=mix(vec3(.06,.24,.07),vec3(.73,1.,.16),smoothstep(.28,.77,vapor));
		op=.21+vapor*.76;
		// Burbujas de distintos tamaños. Crecen y estallan a ritmos independientes.
		for(int j=0;j<2;j++){
			float plano=float(j);
			vec2 cel=uv*(4.6+plano*4.)+vec2(1.7*plano,.2);
			vec2 id=floor(cel);
			float n=aleatorio(id+plano*17.);
			float ciclo=fract(n*13.+t*(.33+.41*n));
			vec2 centro=vec2(.27+.43*aleatorio(id+5.)+.052*sin(t*2.+n*15.),
				.3+.4*aleatorio(id+27.)+.046*cos(t*1.6+n*18.));
			vec2 q=fract(cel)-centro;
			float radio=(.09+.19*aleatorio(id+11.))*smoothstep(.0,.53,ciclo);
			float peso=smoothstep(.01,.21,ciclo)*(1.-smoothstep(.79,1.,ciclo))*smoothstep(.08,.4,n);
			float borde_burbuja=linea(length(q)-radio,.018);
			float reflejo=exp(-length(q+vec2(.39,.54)*radio)*34.);
			float burbuja=(borde_burbuja*.65+reflejo*1.7)*peso;
			color+=vec3(.58,.91,.29)*burbuja;
			op+=burbuja;
		}
	}else if(tipo==3){
		float bruma=nubes(p*3.+vec2(sin(t*.6),cos(t*.6)));
		float ondas=sin(6.*a-3.*t+r*12.+bruma*6.)*.04;
		float runas=linea(r-.63,.01)*smoothstep(-.5,.1,sin(24.*a-4.*t));
		float sello=linea(r-.71,.006)+linea(r-.54,.006)+runas;
		float flujo=exp(-abs(r-.59+ondas)*12.);
		color=mix(vec3(.28,.055,.63),vec3(.82,.44,1.),bruma)+vec3(.68,.76,1.)*(sello+flujo);
		op=.21+bruma*.45+sello+flujo*.6;
	}else if(tipo==4){
		float estrella=pow(abs(cos(2.*a)),16.);
		float halo=.43+.20*estrella;
		float oro=linea(r-halo,.013)+linea(r-.70,.007)+linea(r-.74,.009)*step(.3,cos(32.*a+t));
		float rayos=pow(abs(cos(a*14.+.5*t)),12.)*(1.-smoothstep(.44,.8,r));
		vec2 cel=uv*7.;
		float brillo=destello(fract(cel)-.5+.56*(vec2(aleatorio(floor(cel)),aleatorio(floor(cel)+11.))-.5))*pow(.5+.5*sin(3.*t+aleatorio(floor(cel))*40.),3.);
		color=vec3(1.,.56,.07)+vec3(.25,.44,.76)*(oro+brillo+rayos);
		op=.22+.18*sin(t*2.)+oro+brillo+rayos*.62;
	}else{
		float niebla=nubes(p*1.9+vaiven*.37);
		float velos=nubes(p*2.7+vaiven.yx*.45+vec2(niebla,-niebla));
		color=mix(vec3(.39,.57,.64),vec3(.93,1.,1.),velos);
		op=smoothstep(.16,.88,niebla*.65+velos*.55)*.84;
	}
	COLOR=vec4(color,clamp(op,0.,1.)*borde);
}