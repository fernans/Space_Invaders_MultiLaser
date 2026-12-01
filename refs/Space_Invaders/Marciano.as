package  {
	
	import com.greensock.TweenNano;
	import flash.display.MovieClip;
	import flash.events.Event;
	
	public class Marciano extends MovieClip {
		
		public static const ESTADO_NORMAL=1;
		public static const ESTADO_NERVIOSO=1.1;
		public static const ESTADO_COGIDO=2;
		public static const ESTADO_EXPLOSION=3;
		
		public var tipo:Number=1;	// modelos de marciano 1..3
		public var estado:Number=-1;
		public var edad:Number=0;
		public var siguientedisparo:Number=0;
		
		public var vida:Number=1;
		public var limitenormal:Number=5;
		public var limitenervioso:Number=2;
		public var dispara:Number=5;
		public var disparaPorcentaje:Number=0;
		public var puntosAcierto:Number=200;
		public var puntosTiempo:Number=-100;
		public var puntosDisparo:Number=-50;
		
		public function Marciano() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE, init);
		}
		
		public function init(e:Event=null) {
			removeEventListener(Event.ADDED_TO_STAGE, init);
			cambioEstado(Marciano.ESTADO_NORMAL);
			// traducir limites, de tiempo a frames
			limitenormal*=stage.frameRate;
			limitenervioso*=stage.frameRate;
			dispara*=stage.frameRate;
			vida*=stage.frameRate;
			addEventListener(Event.ENTER_FRAME, frame);
		}
		
		public function frame(e:Event=null) {
			if (estado==Marciano.ESTADO_NORMAL) {
				edad++;
				if (edad>limitenormal) cambioEstado(Marciano.ESTADO_NERVIOSO);
				// movimiento oscilatorio
				sprite.x=(Math.sin(Math.PI*edad*20/180)*30);
				sprite.y=(Math.cos(Math.PI*edad*14/180)*30);
				siguientedisparo++;
				if (siguientedisparo>dispara) disparar();
			} else if (estado==Marciano.ESTADO_NERVIOSO) {
				edad++;
				if (edad>(limitenormal+limitenervioso)) cambioEstado(Marciano.ESTADO_EXPLOSION);
				// movimiento oscilatorio
				sprite.x=(Math.sin(Math.PI*edad*100/180)*15);
				sprite.y=(Math.cos(Math.PI*edad*70/180)*15);
				siguientedisparo++;
				if (siguientedisparo>dispara) disparar();
			} else if (estado==Marciano.ESTADO_COGIDO) {
				sprite.x=(Math.sin(Math.PI*edad*20/180)*30);
				sprite.y=(Math.cos(Math.PI*edad*14/180)*30);
				vida--;
				edad++; limitenormal++; //avanza vida (para mov.) pero alargo su limite, para que no cuente
				if (vida<=0) cambioEstado(Marciano.ESTADO_EXPLOSION);
			} else if (estado==Marciano.ESTADO_EXPLOSION) {
				removeEventListener(Event.ENTER_FRAME,frame);
				// sumar puntos
				if (vida>0) //ha muerto por tiempo
					(parent as SpaceInvaders).sumarPuntos(puntosTiempo);
				else // lo ha matado el jugador
					(parent as SpaceInvaders).sumarPuntos(puntosAcierto);
				//esperar animacion
				//y morir
				TweenNano.delayedCall(1.5,morir);
			}
		}
		
		public function cambioEstado(nuevoEstado:Number) {
			if (estado!=Marciano.ESTADO_EXPLOSION && nuevoEstado!=estado) {
				estado=nuevoEstado;
				gotoAndStop(Math.floor(estado));
				sprite.gotoAndStop(tipo);
			}
		}
		
		public function disparar() {
			siguientedisparo=0;
			if (disparaPorcentaje<Math.random()) {
				var d:Disparo = new Disparo();
				d.puntos=puntosDisparo;
				d.x=this.x;
				d.y=this.y;
				(parent as MovieClip).addChild(d);
			}
		}
		
		public function morir() {
			(parent as SpaceInvaders).marcianoMenos(this);
		}
		
	}
	
}
