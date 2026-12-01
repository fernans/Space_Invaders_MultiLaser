package  {
	
	import flash.display.MovieClip;
	import flash.display.DisplayObject;
	import flash.ui.Mouse;
	import flash.display.StageDisplayState;
	import flash.display.StageScaleMode;
	import flash.events.Event;
	import flash.net.URLRequest;
	import flash.net.URLLoader;
	import flash.xml.XMLDocument;
	import flash.xml.XMLNode;
	import com.greensock.TweenNano;
	import com.greensock.TweenMax;
	import flash.events.MouseEvent;
	import flash.events.KeyboardEvent;
	import flash.ui.Keyboard;
	import flash.geom.Point;
	import flash.display.Shape;
	import flash.display.BitmapData;
	import flash.geom.Matrix;
	import flash.net.Socket;
	import flash.events.ProgressEvent;
	import flash.events.IOErrorEvent;
	import flash.media.Video;
	import flash.net.NetStream;
	import flash.net.NetConnection;
	import flash.events.AsyncErrorEvent;
	import flash.events.NetStatusEvent;
	import flash.media.Sound;
	import flash.media.SoundChannel;
	import flash.media.SoundTransform;
	import flash.system.Capabilities;
	import com.greensock.easing.Linear;
	
	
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
		public var conf_sizeMin:Number=0.1;
		public var conf_sizeMax:Number=0.3;
		public var conf_tMin:Number=5;
		public var conf_tMax:Number=10;
		public var conf_crearcada:Number=3;
		
		public var conf_e_usasr:Boolean=false;
		public var conf_e_sizeMin:Number=0.1;
		public var conf_e_sizeMax:Number=0.3;
		public var conf_e_tMin:Number=5;
		public var conf_e_tMax:Number=10;
		public var conf_e_crearcada:Number=3;
		public var conf_e_limitenormal:Number=5;
		public var conf_e_limitenervioso:Number=2;
		public var conf_e_puntosTiempo:Number=-100;
		
		public var conf_vida:Number=1;
		public var conf_limitenormal:Number=5;
		public var conf_limitenervioso:Number=2;
		public var conf_dispara:Number=2;
		public var conf_disparaPorcentaje:Number=0.5;
		public var conf_puntosAcierto:Number=200;
		public var conf_puntosTiempo:Number=-100;
		public var conf_puntosDisparo:Number=-50;
		
		public var conf_oscx:Number=1;
		public var conf_oscy:Number=1;
		public var conf_e_oscx:Number=1;
		public var conf_e_oscy:Number=1;
		
		public var marcianos:MovieClip=new MovieClip();
		public var cursores:MovieClip=new MovieClip();
		public var g:GameOver;
		public var clientSocket:Socket;
		var channel1:SoundChannel;
		var channel2:SoundChannel;
		
		public function SpaceInvaders() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE,preInit);
		}
		
		public function preInit(e:Event) {
			if (!Capabilities.isDebugger) {
				stage.displayState=StageDisplayState.FULL_SCREEN_INTERACTIVE;
				stage.scaleMode=StageScaleMode.EXACT_FIT;
				Mouse.hide();
			}
			cursores.visible=false;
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
					if (node.attributes.marcianosmax!=null) this.conf_marcianosMax=node.attributes.marcianosmax;
					if (node.attributes.debug!=null) cursores.visible=node.attributes.debug;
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
					if (node.attributes.min!=null) this.conf_sizeMin=node.attributes.min;
					if (node.attributes.max!=null) this.conf_sizeMax=node.attributes.max;
					if (node.attributes.tmin!=null) this.conf_tMin=node.attributes.tmin;
					if (node.attributes.tmax!=null) this.conf_tMax=node.attributes.tmax;
					if (node.attributes.oscx!=null) this.conf_oscx=node.attributes.oscx;
					if (node.attributes.oscy!=null) this.conf_oscy=node.attributes.oscy;
				}
				if (node.localName=="especiales") {
					trace("especiales");
					conf_e_usasr=true;
					if (node.attributes.cada!=null) this.conf_e_crearcada=node.attributes.cada;
					if (node.attributes.normal!=null) this.conf_e_limitenormal=node.attributes.normal;
					if (node.attributes.nervioso!=null) this.conf_e_limitenervioso=node.attributes.nervioso;
					if (node.attributes.puntos!=null) this.conf_e_puntosTiempo=node.attributes.puntos;
					if (node.attributes.min!=null) this.conf_e_sizeMin=node.attributes.min;
					if (node.attributes.max!=null) this.conf_e_sizeMax=node.attributes.max;
					if (node.attributes.tmin!=null) this.conf_e_tMin=node.attributes.tmin;
					if (node.attributes.tmax!=null) this.conf_e_tMax=node.attributes.tmax;
					if (node.attributes.oscx!=null) this.conf_e_oscx=node.attributes.oscx;
					if (node.attributes.oscy!=null) this.conf_e_oscy=node.attributes.oscy;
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
			// video loop fondo
			var video:Video=new Video(stage.stageWidth, stage.stageHeight);
			fondo.addChild(video);
			var nc:NetConnection=new NetConnection();
			nc.connect(null);
			var ns:NetStream=new NetStream(nc);
			ns.client=this;
			ns.addEventListener(NetStatusEvent.NET_STATUS, netStatus);
			video.attachNetStream(ns);
			ns.play("fondo.mov");

			// sonidos de fondo (en loop)
			var sonido1:Sound=new Sound(new URLRequest("sonido1.mp3"));
			channel1 = sonido1.play(0,int.MAX_VALUE);
			channel1.soundTransform=new SoundTransform(1);	// empezar con 1a pista ON
			var sonido2:Sound=new Sound(new URLRequest("sonido2.mp3"));
			channel2 = sonido2.play(0,int.MAX_VALUE);
			channel2.soundTransform=new SoundTransform(0);
			
			// quitar marcadores no deseados
			marcadorPuntos.visible=false;
			
			fondo.addChild(marcianos);
			addChild(cursores);
			
			stage.addEventListener(MouseEvent.MOUSE_DOWN, pulsar);
			stage.addEventListener(MouseEvent.MOUSE_MOVE, mover);
			stage.addEventListener(MouseEvent.MOUSE_UP, soltar);
			stage.addEventListener(Event.ENTER_FRAME, frame);
			
			stage.addEventListener(KeyboardEvent.KEY_DOWN, tecla);
			//jugar();
			finJuego();
			crearMarciano();
			crearEspecial();
			
			// iniciar conexsion con server multiblob
			server_init();
		}
		
		public function tecla(e:KeyboardEvent) {
			if (e.keyCode==Keyboard.SPACE) {
				if (jugando) finJuego();
				else jugar();
			}
			if (e.keyCode==Keyboard.ENTER) {
				// cambio video fondo
				if (channel1.soundTransform.volume<0.5) {
					TweenMax.to(channel1, 2, {volume:1});
					TweenMax.to(channel2, 2, {volume:0});
				} else {
					TweenMax.to(channel1, 2, {volume:0});
					TweenMax.to(channel2, 2, {volume:1});
				}
			}
		}
		
		public function jugar() {
			tiempo=conf_tiempo;
			marcadorTiempo.visible=true;
			puntos=0;
			jugando=true;
			/*
			if (g!=null) {
				removeChild(g);
				g=null;
			}
			//*/
			//crearMarciano(); //lanzar 1er marciano
		}
		
		public function finJuego() {
			while (marcianos.numChildren>0) (marcianos.getChildAt(0) as Marciano).morir();
			//marcianos.removeChildren();
			jugando=false;
			tiempo=0;
			marcadorTiempo.text="0";
			marcadorTiempo.visible=false;
			//g = new GameOver();
			//g.score.text=puntos.toString();
			//addChild(g);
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
				m.tipo=1+Math.floor(Math.random()*Marciano.modelos);	//elegir aleatoriamente
				m.vida=this.conf_vida;
				m.limitenormal=this.conf_limitenormal;
				m.limitenervioso=this.conf_limitenervioso;
				m.dispara=this.conf_dispara;
				m.disparaPorcentaje=this.conf_disparaPorcentaje;
				// puntuaciones
				m.puntosAcierto=this.conf_puntosAcierto;
		 		m.puntosTiempo=this.conf_puntosTiempo;
		 		m.puntosDisparo=this.conf_puntosDisparo;
				// oscilacion
				m.oscx=this.conf_oscx;
				m.oscy=this.conf_oscy;
				// posicionar
				var tx:Number=(stage.stageWidth*Math.random()*0.8)+(stage.stageWidth*0.1);
				//var ty:Number=(stage.stageHeight*Math.random());
				//m.y=ty;
				//if (Math.random()<0.5) m.x=-m.width; else m.x=stage.stageWidth+m.width; //poscion salida
				m.x=tx; m.y=-0.5*m.height;	// posicion de salida (arriba)
				m.scaleX=m.scaleY=conf_sizeMin+(Math.random()*(conf_sizeMax-conf_sizeMin));
				var velocidad:Number=conf_tMin+Math.random()*(conf_tMax-conf_tMin);
				
				// agregar y lanzar
				TweenNano.to(m,velocidad,{x:tx, y:stage.stageHeight+m.height, ease: Linear.easeNone});	// y:ty
				marcianos.addChild(m);
			}
			TweenNano.delayedCall(conf_crearcada,crearMarciano);
		}
		
		public function crearEspecial() {
			if (jugando) {
				//trace("especial");
				var m:Marciano=new Marciano();
				// tipo y valores base
				m.tipo=Marciano.inicio_especiales+Math.floor(Math.random()*Marciano.modelos_especiales);	//elegir aleatoriamente
				m.vida=this.conf_vida;
				m.limitenormal=this.conf_e_limitenormal;
				m.limitenervioso=this.conf_e_limitenervioso;
				m.dispara=this.conf_dispara;
				m.disparaPorcentaje=this.conf_disparaPorcentaje;
				// puntuaciones
				m.puntosAcierto=this.conf_puntosAcierto;
		 		m.puntosTiempo=this.conf_e_puntosTiempo;
		 		m.puntosDisparo=this.conf_puntosDisparo;
				// oscilacion
				m.oscx=this.conf_e_oscx;
				m.oscy=this.conf_e_oscy;
				// posicionar
				var tx:Number=(stage.stageWidth*Math.random()*0.8)+(stage.stageWidth*0.1);
				//var ty:Number=(stage.stageHeight*Math.random());
				//m.y=ty;
				//if (Math.random()<0.5) m.x=-m.width; else m.x=stage.stageWidth+m.width; //poscion salida
				m.x=tx; m.y=-0.5*m.height;	// posicion de salida (arriba)
				m.scaleX=m.scaleY=conf_e_sizeMin+(Math.random()*(conf_e_sizeMax-conf_e_sizeMin));
				var velocidad:Number=conf_e_tMin+Math.random()*(conf_e_tMax-conf_e_tMin);
				
				// agregar y lanzar
				TweenNano.to(m,velocidad,{x:tx, y:stage.stageHeight+m.height, ease: Linear.easeNone});	// y:ty
				marcianos.addChild(m);
			}
			TweenNano.delayedCall(conf_e_crearcada,crearEspecial);
		}
		
		
		public function marcianoMenos(m:Marciano) {
			marcianos.removeChild(m);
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
					var objs:Array=marcianos.getObjectsUnderPoint(new Point(e.stageX,e.stageY));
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
		
		
		// ------------------------------------------------------------------------------------------- SERVER
		
		public function server_init() {
			// CLIENT SERVER CONNECTION 
			//Create socket and attach event listeners 
			clientSocket = new Socket(); 
			clientSocket.addEventListener( Event.CONNECT, connectionMade ); 
			clientSocket.addEventListener( Event.CLOSE, connectionClosed );
			clientSocket.addEventListener( IOErrorEvent.IO_ERROR, socketFailure ); 
			//socket.addEventListener( SecurityErrorEvent.SECURITY_ERROR, securityError ); 
			clientSocket.addEventListener( ProgressEvent.SOCKET_DATA, dataReceived );
			clientSocket.connect( "127.0.0.1", 8080 ); //Try to connect
		}
		public var socket_message:String="";
		public function dataReceived(e:ProgressEvent=null) {
			while(clientSocket.bytesAvailable>0) {
				var byte:int=clientSocket.readByte();
				if (byte!=13) {
					var temp:String=String.fromCharCode(byte);
					//trace("<< "+temp);
					socket_message+=temp;
				} else {
					//trace("JSON: "+socket_message);
					var obj:Object=JSON.parse(socket_message);
					socket_message="";
					
					//trace("Objt: "+obj.blobs);
					trace("blobs: "+obj.blobs.length);
					/*
					for (var i:uint=0; i<obj.blobs.length; i++) {
						trace("   ["+i+"] x="+obj.blobs[i].x+"     y="+obj.blobs[i].y);
					}
					//*/
					cursores.removeChildren();
					// distribuir blobs
					if (obj!=null && obj.blobs!=null) {
							for (var m:uint=0; m<marcianos.numChildren; m++)
								(marcianos.getChildAt(m) as Marciano).update(obj.blobs);
							for (var c:uint=0; c<obj.blobs.length; c++) {
								var cc:Cursor=new Cursor();
								cc.x=obj.blobs[c].x*stage.stageWidth;
								cc.y=obj.blobs[c].y*stage.stageHeight;
								cursores.addChild(cc);
							}
					}					
				}
			}
		}
		private function connectionMade( event:Event ):void { 
			trace( "SOCKET CONNECTED" ); 
		}
		private function connectionClosed( event:Event ):void { 
			trace( "SOCKET DIS-CONNECTED" ); 
		}
		private function socketFailure( event:Event ):void {
			// nothing
		}
		
		
		// ---------------------------------------------------------------------------------- VIDEOS
			// ================================================= METADATAS ===============================
		public function onXMPData(infoObject:Object):void {}
		public function asyncErrorHandler(event:AsyncErrorEvent):void {
			trace("asyncErrorHandler: "+event.text);  // this will handle any errors with video playback  
		}
		public function onMetaData(newMeta:Object):void {  
			//trace("Metadata: duration=" + newMeta.duration + " width=" + newMeta.width + " height=" + newMeta.height + " framerate=" + newMeta.framerate);  // traces what it says  
		}
		public function onPlayStatus(status:Object):void {}
		function netStatus(event:NetStatusEvent):void  { 
			//trace(event.info.code);  // this will handle any events that are fired when the video is playing back  
			switch(event.info.code)  //  switch statement to handle the various events with the NetConnection  
			{  
				/*/
				case "NetStream.Play.StreamNotFound": //error if stream file not found in location specified
				break;
				case "NetStream.Buffer.Full":  //  when our buffer is full fire the code below  
				break;  
				case "NetStream.Buffer.Empty":  //  when our buffer is empty fire the code below   
				break;  
				case "NetStream.Play.Start":  //  when our video starts playing we fire the code below  
				break; 
				case "NetStream.Seek.Notify":  // when you seek with the scrubber it sends a notify signal of the time  
				break;  
				case "NetStream.Seek.InvalidTime":  // when you release the scrubber ahead of the video that has been loaded, you get this error.  it will jump you back to the last frame that has been loaded  
				break;  
				case "NetStream.Buffer.Flush":
				break;
				//*/
				//case "NetStream.Play.Stop":  // when you reach the end of the video  
				case "NetStream.Buffer.Empty":
					(event.target as NetStream).seek(0);  // seek the video to the first frame	
					(event.target as NetStream).resume(); 
				break;  
			}  
		} 
		// ================================================= METADATAS ===============================
		
		
	} // class
	
} // package
