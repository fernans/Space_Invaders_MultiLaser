package  {
	
	import com.greensock.TweenNano;
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.geom.Point;
	import flash.display.Bitmap;
	import flash.display.BitmapData;
	import flash.geom.Rectangle;
	import flash.display.DisplayObject;
	
	public class Marciano extends MovieClip {
		
		public static const ESTADO_NORMAL=1;
		public static const ESTADO_NERVIOSO=1.1;
		public static const ESTADO_COGIDO=2;
		public static const ESTADO_EXPLOSION=3;
		
		public static const modelos:Number=7;
		public var tipo:Number=1;	// modelos de marciano 1..7
		public var estado:Number=-1;
		public var edad:Number=0;
		public var siguientedisparo:Number=0;
		
		public static const inicio_especiales:Number=8;
		public static const modelos_especiales:Number=4;
		
		public var vida:Number=1;
		public var limitenormal:Number=5;
		public var limitenervioso:Number=2;
		public var dispara:Number=5;
		public var disparaPorcentaje:Number=0;
		public var puntosAcierto:Number=200;
		public var puntosTiempo:Number=-100;
		public var puntosDisparo:Number=-50;

		public var oscx:Number=1;
		public var oscy:Number=1;
		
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
		
		public function update(blobs:Array) {
			if (estado==Marciano.ESTADO_EXPLOSION) return;	// ignorar los que ya están explotando
			var atrapado:Boolean=false;
			for (var i:uint=0;i<blobs.length;i++) {
				var punto:Point=new Point(blobs[i].x*stage.stageWidth, blobs[i].y*stage.stageHeight);
				// pasar a coordenadas del marciano
				//punto=this.globalToLocal(punto);
				punto.x-=this.x;
				punto.y-=this.y;
				// determinar si le está señalando
				//trace(this.name+"   "+punto.x+", "+punto.y+"          "+((punto.x>0 && punto.x<width && punto.y>0 && punto.y<height)?"*":""));
				if (punto.x>-(width*0.5) && punto.x<(width*0.5) && punto.y>-(height*0.5) && punto.y<(height*0.5)) {
					atrapado=true;
					break;
				}
			}
			if (atrapado) {
				if (estado==Marciano.ESTADO_NORMAL || estado==Marciano.ESTADO_NERVIOSO) cambioEstado(Marciano.ESTADO_COGIDO);
			} else {
				if (estado==Marciano.ESTADO_COGIDO) cambioEstado(Marciano.ESTADO_NORMAL);
			}
		}
		
		public function frame(e:Event=null) {
			if (estado==Marciano.ESTADO_NORMAL) {
				edad++;
				if (edad>limitenormal) cambioEstado(Marciano.ESTADO_NERVIOSO);
				// movimiento oscilatorio
				sprite.x=(Math.sin(oscx*(edad/stage.frameRate)*2*Math.PI)*30);
				sprite.y=(Math.cos(oscy*(edad/stage.frameRate)*2*Math.PI)*30);
				siguientedisparo++;
				if (siguientedisparo>dispara) disparar();
			} else if (estado==Marciano.ESTADO_NERVIOSO) {
				edad++;
				if (edad>(limitenormal+limitenervioso)) morir(); //cambioEstado(Marciano.ESTADO_EXPLOSION);
				// movimiento oscilatorio
				sprite.x=(Math.sin(oscx*5*(edad/stage.frameRate)*2*Math.PI)*15);
				sprite.y=(Math.cos(oscy*5*(edad/stage.frameRate)*2*Math.PI)*15);
				siguientedisparo++;
				if (siguientedisparo>dispara) disparar();
			} else if (estado==Marciano.ESTADO_COGIDO) {
				sprite.x=(Math.sin(oscx*(edad/stage.frameRate)*2*Math.PI)*30);
				sprite.y=(Math.cos(oscy*(edad/stage.frameRate)*2*Math.PI)*30);
				vida--;
				edad++; limitenormal++; //avanza vida (para mov.) pero alargo su limite, para que no cuente
				if (vida<=0) cambioEstado(Marciano.ESTADO_EXPLOSION);
			} else if (estado==Marciano.ESTADO_EXPLOSION) {
				removeEventListener(Event.ENTER_FRAME,frame);
				TweenNano.killTweensOf(this);
				// sumar puntos
				if (vida>0) //ha muerto por tiempo
					(parent.parent.parent as SpaceInvaders).sumarPuntos(puntosTiempo);
				else // lo ha matado el jugador
					(parent.parent.parent as SpaceInvaders).sumarPuntos(puntosAcierto);
				//esperar animacion
				//y morir
				TweenNano.delayedCall(1.5,morir);
			}
			if (this.y>(stage.stageHeight+(this.height*0.5))) morir();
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
			if (disparaPorcentaje>0 && disparaPorcentaje<Math.random() && parent.parent!=null) {
				var d:Disparo = new Disparo();
				d.puntos=puntosDisparo;
				d.x=this.x;
				d.y=this.y;
				(parent.parent as MovieClip).addChild(d);
			}
		}
		
		public function morir() {
			TweenNano.killTweensOf(this);
			removeEventListener(Event.ENTER_FRAME, frame);
			if (parent!=null && parent.parent!=null && parent.parent.parent!=null)	(parent.parent.parent as SpaceInvaders).marcianoMenos(this);
		}
		
	}
	
}
