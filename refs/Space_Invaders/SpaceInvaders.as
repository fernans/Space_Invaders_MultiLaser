package  {
	
	import flash.display.MovieClip;
	import flash.ui.Mouse;
	import flash.display.StageDisplayState;
	import flash.display.StageScaleMode;
	import flash.events.Event;
	import flash.net.URLRequest;
	import flash.net.URLLoader;
	import flash.xml.XMLDocument;
	import flash.xml.XMLNode;
	import com.greensock.TweenNano;
	import flash.events.MouseEvent;
	import flash.geom.Point;
	import flash.display.Shape;
	import flash.display.BitmapData;
	import flash.geom.Matrix;
	
	public class SpaceInvaders extends MovieClip {
		
		public var xmlLoader:URLLoader;
		
		public var jugando:Boolean=false;
		public var tiempo:Number=0;
		public var puntos:Number=0;
		public var temblando:Number=0;
		public var currentMarcianos:Number=0;
		
		public var pulsado:Boolean=false;
		public var lastX:Number=NaN;
		public var lastY:Number=NaN;
		public var lastMarciano:Marciano=null;
		
		// configurables (tiempos en segundos)
		public var conf_tiempo:Number=60;
		public var conf_marcianosMax:Number=5;
		public var conf_crearcada:Number=3;
		public var conf_vida:Number=1;
		public var conf_limitenormal:Number=5;
		public var conf_limitenervioso:Number=2;
		public var conf_dispara:Number=2;
		public var conf_disparaPorcentaje:Number=0.5;
		public var conf_puntosAcierto:Number=200;
		public var conf_puntosTiempo:Number=-100;
		public var conf_puntosDisparo:Number=-50;
		
		public function SpaceInvaders() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE,preInit);
		}
		
		public function preInit(e:Event) {
			//stage.displayState=StageDisplayState.FULL_SCREEN_INTERACTIVE;
			//stage.scaleMode=StageScaleMode.NO_SCALE;
			//StageScaleMode.EXACT_FIT;
			Mouse.hide();
			xmlLoader = new URLLoader();
			xmlLoader.addEventListener(Event.COMPLETE,parser);
			xmlLoader.load(new URLRequest("config.xml"));
		}
		
		public function parser(e:Event=null) {
			// PARSER DE XML-CONFIG
			var xml:XMLDocument = new XMLDocument(xmlLoader.data);
			var node:XMLNode = xml.firstChild;
			node=node.firstChild;
			while (node!=null) {
				if (node.localName=="partida") {
					trace("partida:");
					if (node.attributes.tiempo!=null) this.conf_tiempo=node.attributes.tiempo;
					if (node.attributes.marcianosMax=="true") this.conf_marcianosMax=node.attributes.marcianosMax;
				}
				if (node.localName=="jugador") {
					trace("jugador");
					if (node.attributes.sujetar!=null) this.conf_vida=node.attributes.sujetar;
					if (node.attributes.puntos!=null) this.conf_puntosAcierto=node.attributes.puntos;
				}
				if (node.localName=="marcianos") {
					trace("marcianos");
					if (node.attributes.cada!=null) this.conf_crearcada=node.attributes.cada;
					if (node.attributes.normal!=null) this.conf_limitenormal=node.attributes.normal;
					if (node.attributes.nervioso!=null) this.conf_limitenervioso=node.attributes.nervioso;
					if (node.attributes.puntos!=null) this.conf_puntosTiempo=node.attributes.puntos;
				}
				if (node.localName=="disparos") {
					trace("disparos");
					if (node.attributes.cada!=null) this.conf_dispara=node.attributes.cada;
					if (node.attributes.porcentaje!=null) this.conf_disparaPorcentaje=node.attributes.porcentaje;
					if (node.attributes.puntos!=null) this.conf_puntosTiempo=node.attributes.puntos;
				}
				node=node.nextSibling;
			}
			init();
		}
		
		public function init(e:Event=null) {
			stage.addEventListener(MouseEvent.MOUSE_DOWN, pulsar);
			stage.addEventListener(MouseEvent.MOUSE_MOVE, mover);
			stage.addEventListener(MouseEvent.MOUSE_UP, soltar);
			stage.addEventListener(Event.ENTER_FRAME, frame);
			//jugar();
			finJuego();
			crearMarciano();
		}
		
		public function jugar() {
			tiempo=conf_tiempo;
			puntos=0;
			jugando=true;
			//crearMarciano(); //lanzar 1er marciano
		}
		
		public function finJuego() {
			jugando=false;
			tiempo=0;
			marcadorTiempo.text="0";
			var g:GameOver = new GameOver();
			g.score.text=puntos.toString();
			addChild(g);
		}
		
		public function frame(e:Event) {
			if (jugando) {
				marcadorPuntos.text=puntos.toString();
				marcadorTiempo.text=Math.ceil(tiempo).toString();
				tiempo-=(1/stage.frameRate);
				if (tiempo<=0) finJuego();
				if (temblando>0) {
					temblando--;
					//temblar
						this.x=(Math.random()*20)-10;
						this.y=(Math.random()*20)-10;
					if (temblando<=0) { //detener temblor
						this.x=0; this.y=0;
					}
				}
			}
		}
		
		public function sumarPuntos(p:Number) {
			if (jugando) puntos+=p;
			if (puntos<0) puntos=0; //limite por debajo (no puntos negativos)
		}
		
		public function temblar(p:Number) {
			if (jugando) {
				sumarPuntos(p);
				temblando=10;
			}
		}
		
		public function crearMarciano() {
			if (jugando && currentMarcianos<conf_marcianosMax) {
				currentMarcianos++;
				var m:Marciano=new Marciano();
				// tipo y valores base
				m.tipo=1+Math.floor(Math.random()*4);	//elegir aleatoriamente
				m.vida=this.conf_vida;
				m.limitenormal=this.conf_limitenormal;
				m.limitenervioso=this.conf_limitenervioso;
				m.dispara=this.conf_dispara;
				m.disparaPorcentaje=this.conf_disparaPorcentaje;
				// puntuaciones
				m.puntosAcierto=this.conf_puntosAcierto;
		 		m.puntosTiempo=this.conf_puntosTiempo;
		 		m.puntosDisparo=this.conf_puntosDisparo;
				// posicionar
				var tx:Number=(stage.stageWidth*0.8*Math.random())+(stage.stageWidth*0.2*0.5);
				var ty:Number=(stage.stageHeight*0.7*Math.random())+(stage.stageWidth*0.1*0.5);
				m.y=ty;
				if (Math.random()<0.5) m.x=-m.width; else m.x=stage.stageWidth+m.width; //poscion salida
				m.scaleX=m.scaleY=0.2+(Math.random()*0.8*0.5);
				
				// agregar y lanzar
				TweenNano.to(m,1,{x:tx, y:ty});
				addChild(m);
			}
			TweenNano.delayedCall(conf_crearcada,crearMarciano);
		}
		
		public function marcianoMenos(m:Marciano) {
			removeChild(m);
			currentMarcianos--;
		}
		
		public function pulsar(e:MouseEvent) {
			pulsado=true;
			//lastX=e.stageX-10; lastY=e.stageY;
			mover(e);
		}
		
		public function soltar(e:Event) {
			/*
			// pasar por todos los Marcianos
			for (var i:int=0; i<this.numChildren;i ++) {
				var ob:Marciano = (this.getChildAt(i) as Marciano);
				if (ob!=null) {
					// soltar cualquier marciano pulsado
					if (ob.estado==Marciano.ESTADO_COGIDO) ob.cambioEstado(Marciano.ESTADO_NORMAL);
				}
			}
			//*/
			//if (lastMarciano!=null) lastMarciano.cambioEstado(Marciano.ESTADO_NORMAL);
			//lastMarciano=null;
			pulsado=false;
			if (lastMarciano!=null) lastMarciano.cambioEstado(Marciano.ESTADO_NORMAL);
			lastMarciano=null;
		}
		
		public function mover(e:MouseEvent) {
			if (pulsado) {
				var dist:Number=Math.abs(e.stageX-lastX)+Math.abs(e.stageY-lastY);
				//if (dist>10) { // comprobar si se ha salido
					var encontrado:Boolean=false;
					var objs:Array=this.getObjectsUnderPoint(new Point(e.stageX,e.stageY));
					for (var i:int=objs.length; i>0; i--) {
						try {
							var ob:Marciano = ((objs[i-1] as Shape).parent.parent as Marciano);
							// comprobar pulsado sobre pixel visible
							 var bmapData:BitmapData = new BitmapData(ob.width, ob.height, true, 0x00000000);
							 var m:Matrix=new Matrix();
							 m.scale(ob.scaleX,ob.scaleY);
							 m.translate(ob.width/2,ob.height/2);
							 // new Matrix(1,0,0,1,ob.width/2,ob.height/2)
							 bmapData.draw(ob, m);
							 var p:Point = new Point(e.stageX-ob.x+ob.width/2,e.stageY-ob.y+ob.height/2);
							 var returnVal:Boolean = bmapData.hitTest(new Point(0,0), 120 , p );
							 bmapData.dispose();
							 if (returnVal)	{
								 if (lastMarciano!=null) lastMarciano.cambioEstado(Marciano.ESTADO_NORMAL); //soltar al anterior
								 ob.cambioEstado(Marciano.ESTADO_COGIDO);
								 lastMarciano=ob;
								 encontrado=true;
								 break;
							 } // solo el primero
						} catch(e:Error) {}; // es Marciano
					} // para cada objeto
					if (!encontrado && lastMarciano!=null) lastMarciano.cambioEstado(Marciano.ESTADO_NORMAL); //soltar al anterior
					lastX=e.stageX; lastY=e.stageY;
				//}
			}
		}
		
	}
	
}
