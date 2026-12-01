package  {
	
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.net.SharedObject;
	import flash.media.Camera;
	import flash.display.BitmapData;
	import flash.display.Bitmap;
	import flash.media.Video;
	import flash.filters.BlurFilter;
	import flash.filters.BitmapFilterQuality;
	import flash.filters.ColorMatrixFilter;
	import flash.geom.Point;
	import flash.geom.Rectangle;
	import flash.events.KeyboardEvent;
	import flash.ui.Keyboard;
	import flash.desktop.NativeApplication;
	import flash.display.Loader;
	import flash.net.URLRequest;
	import flash.utils.ByteArray;
	import flash.filesystem.File;
	import flash.filesystem.FileStream;
	import flash.filesystem.FileMode;
	import com.adobe.images.PNGEncoder;
	import flash.display.LoaderInfo;
	import flash.display.BlendMode;
	import flash.net.ServerSocket;
	import flash.net.Socket;
	import flash.events.ServerSocketConnectEvent;
	import flash.geom.Matrix;
	import flash.display.StageDisplayState;
	
	
	public class MultiBlob extends MovieClip {
		
		private var shared:SharedObject;
		
		var camera:Camera;
		var camimage:BitmapData;
		var clipimage:BitmapData;
		var zeroPoint:Point = new Point(0,0);
		var blur:BlurFilter;
		var blurvalue:Number=10;
		var workimage:BitmapData;
		var outputimage:Bitmap;
		var selectedCursor:Cursor=null;
		
		var showCleanCam:Boolean=false;
		
		var blobs:Array=new Array();
		
		private var calibrationView:MovieClip=new MovieClip();
		private var cursors:MovieClip=new MovieClip();
		private var calibrationCursor:Vector.<Cursor>=new Vector.<Cursor>();
		private var calibrationPoints:Vector.<Point>=new Vector.<Point>();
		private var referencePoints:Vector.<Point>=new Vector.<Point>();
		private var referencesView:MovieClip=new MovieClip();
		private var v:Number=1;	// contrast (multiplier)
		private var o:Number=-400;	// bright (offset add)
		private var lightadjust:ColorMatrixFilter;
		private var homo:FMatrix=new FMatrix();
		
			var minSize:uint=2;		// min Widht & height to considere a blob
			var maxSize:uint=20;	// max width or height to discard a blob
			var maxBlobs:uint=100; // max number of blobs to detect
			var mirrored:Boolean=false;
			var mirrorMat:Matrix=new Matrix();
		
			var FLOOD_FILL_COLOR:uint=0xff0000ff;
			var PROCESSED_COLOR:uint=0x00ff00ff;
			
		private var server:ServerSocket=new ServerSocket();
		private var clientSockets:Array=new Array();	// client sockets
			
		
		public function MultiBlob() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE, init);
		}
		
		public function init(e:Event) {
			removeEventListener(Event.ADDED_TO_STAGE, init);
			
			camera=Camera.getCamera();
			camera.setMode(1280,720,30);
			camera.setQuality(0,100);
			camera.addEventListener(Event.VIDEO_FRAME, frame);
			var video:Video=new Video(); video.attachCamera(camera);	// force startup camera
			dummy.addChild(video); video.visible=false;
			
			stage.addEventListener(KeyboardEvent.KEY_DOWN, tecla);
			
			// LOAD CONFIG
			shared = SharedObject.getLocal("config","/");
			
			// Calibration (screen) points
			var offset:Number=100;
			var temp:Cursor;
			var ref:Referencia;
			var p:Point;
			//-- cursor 1 (TopLeft)
			temp=new Cursor();
			temp.id1.text=temp.id2.text=temp.id3.text=temp.id4.text="1";
			temp.x=offset;temp.y=offset;
			ref=new Referencia(); ref.x=temp.x; ref.y=temp.y; referencesView.addChild(ref);
			p=new Point(temp.x/camera.width, temp.y/camera.height);
			calibrationPoints.push(p);
			if (shared.data.ref1==undefined) shared.data.ref1=p;
			else p=new Point(shared.data.ref1.x, shared.data.ref1.y);
			referencePoints.push(p);
			temp.x=p.x*camera.width; temp.y=p.y*camera.height;
			calibrationCursor.push(temp);
			
			//-- cursor 2 (TopRight)
			temp=new Cursor();
			temp.id1.text=temp.id2.text=temp.id3.text=temp.id4.text="2";
			temp.x=camera.width-offset;temp.y=offset;
			ref=new Referencia(); ref.x=temp.x; ref.y=temp.y; referencesView.addChild(ref);
			p=new Point(temp.x/camera.width, temp.y/camera.height);
			calibrationPoints.push(p);
			if (shared.data.ref2==undefined) shared.data.ref2=p;
			else p=new Point(shared.data.ref2.x, shared.data.ref2.y);
			referencePoints.push(p);
			temp.x=p.x*camera.width; temp.y=p.y*camera.height;
			calibrationCursor.push(temp);
			
			//-- cursor 3 (BottomLeft)
			temp=new Cursor();
			temp.id1.text=temp.id2.text=temp.id3.text=temp.id4.text="3";
			temp.x=offset;temp.y=camera.height-offset;
			ref=new Referencia(); ref.x=temp.x; ref.y=temp.y; referencesView.addChild(ref);
			p=new Point(temp.x/camera.width, temp.y/camera.height);
			calibrationPoints.push(p);
			if (shared.data.ref3==undefined) shared.data.ref3=p;
			else p=new Point(shared.data.ref3.x, shared.data.ref3.y);
			referencePoints.push(p);
			temp.x=p.x*camera.width; temp.y=p.y*camera.height;
			calibrationCursor.push(temp);
			
			//-- cursor 4 (BottomRight)
			temp=new Cursor();
			temp.id1.text=temp.id2.text=temp.id3.text=temp.id4.text="4";
			temp.x=camera.width-offset;temp.y=camera.height-offset;
			ref=new Referencia(); ref.x=temp.x; ref.y=temp.y; referencesView.addChild(ref);
			p=new Point(temp.x/camera.width, temp.y/camera.height);
			calibrationPoints.push(p);
			if (shared.data.ref4==undefined) shared.data.ref4=p;
			else p=new Point(shared.data.ref4.x, shared.data.ref4.y);
			referencePoints.push(p);
			temp.x=p.x*camera.width; temp.y=p.y*camera.height;
			calibrationCursor.push(temp);
			
			// Config Brillo y Contraste
			if (shared.data.v==undefined) shared.data.v=v;
			else v=shared.data.v;
			if (shared.data.o==undefined) shared.data.o=o;
			else o=shared.data.o;
			if (shared.data.b==undefined) shared.data.b=blurvalue;
			else blurvalue=shared.data.b;
			if (shared.data.min==undefined) shared.data.min=minSize;
			else minSize=shared.data.min;
			if (shared.data.max==undefined) shared.data.max=maxSize;
			else maxSize=shared.data.max;
			if (shared.data.mirror==undefined) shared.data.mirror=mirrored;
			else mirrored=shared.data.mirror;
			
			if (mirrored) {mirrorMat.scale(-1,1);mirrorMat.translate(camera.width,0);}
			
			// preparar imagen a analizar (pasos filtros)
			workimage=new BitmapData(camera.width, camera.height, false, 0xFF000000);
			outputimage=new Bitmap(workimage);
			camimage=workimage.clone();
			clipimage=workimage.clone();
			// load clipimage
			var l:Loader=new Loader();
			l.contentLoaderInfo.addEventListener(Event.COMPLETE, loadedClipImage);
			l.load(new URLRequest("clip.png"));
			// filtro blur
			blur = new BlurFilter();
			blur.blurX = blurvalue; 
			blur.blurY = blurvalue; 
			blur.quality = BitmapFilterQuality.MEDIUM;
			
			// SHOW ALL ON "calibrationView" LAYER
			//calibrationView.visible=false;
			dummy.addChild(calibrationView);
			
			calibrationView.addChild(outputimage);
			calibrationView.addChild(cursors);
			calibrationView.addChild(referencesView);
			referencesView.visible=false;
			for each(var c:Cursor in calibrationCursor) calibrationView.addChild(c);
					
			shared.flush(); //save posible changes (init)
			
			setColorMatrixFilter(v,o);
			homo=FMatrix.homography(calibrationPoints,referencePoints);
			
			
			// SEVER CONECTIONS
			server.addEventListener(ServerSocketConnectEvent.CONNECT, serverConnect);
			server.bind(8080);
			server.listen();
			
		}
		
		public function setColorMatrixFilter(v:Number=0.5, o:Number=0) {
			var matrix:Array = new Array();
            matrix=matrix.concat([v,v,v,0,o]);// red
            matrix=matrix.concat([v,v,v,0,o]);// green
            matrix=matrix.concat([v,v,v,0,o]);// blue
            matrix=matrix.concat([0,0,0,1,0]);// alpha
            lightadjust=new ColorMatrixFilter(matrix);
		}
		
		public function loadedClipImage(e:Event) {
			var l:LoaderInfo=(e.target as LoaderInfo);
			if (l!=null) {
				var bm:Bitmap=(l.content as Bitmap);
				if (bm!=null) {
					var bmd:BitmapData=bm.bitmapData;
					clipimage.draw(bmd);
					trace("clip image: loaded");
				}
			}
		}
		
		
		public function frame(e:Event) {
			textline.text="frame";
			camera.drawToBitmapData(camimage);
			workimage.draw(camimage,mirrorMat);
			
			workimage.draw(clipimage,mirrorMat,null,BlendMode.SUBTRACT,null,true);
			
			workimage.applyFilter(workimage, workimage.rect, zeroPoint, blur);
			workimage.applyFilter(workimage, workimage.rect, zeroPoint, lightadjust);
			
			// analizar imagen
			var mainRect:Rectangle;
			var blobRect:Rectangle;
			blobs=new Array();
			var i:uint;
			
			i=0;
			while (i < maxBlobs)
			{
				mainRect = workimage.getColorBoundsRect(0xffffffff, 0xffffffff);// get the rectangle containing only white pixels
				if (mainRect.isEmpty()) break;// exit if the rectangle is empty
				var x:int = mainRect.x;// get the first column of the rectangle
				// examine column pixel by pixel unless you find the first white pixel
				for (var y:uint = mainRect.y; y < mainRect.y + mainRect.height; y++) {
					if (workimage.getPixel32(x, y) == 0xffffffff) { // blob first pixel
						workimage.floodFill(x, y, FLOOD_FILL_COLOR);// fill it with some color
						blobRect = workimage.getColorBoundsRect(0xffffffff, FLOOD_FILL_COLOR);// get the bounds of the filled area - this is the current blob
						// check if it meets the min and max width and height
						if (blobRect.width>minSize && blobRect.height>minSize && blobRect.width<maxSize && blobRect.height<maxSize) {
							// if so, add the blob rectangle to the array
							var blob:Point=new Point((blobRect.left+blobRect.right)*0.5/workimage.width,(blobRect.top+blobRect.bottom)*0.5/workimage.height);
							blobs.push(blob);
						}
						workimage.floodFill(x, y, PROCESSED_COLOR);// mark blob as processed with some other color
					}
				}
				i++;// increase number of detected blobs
			};
			
			if (showCleanCam) {
				camera.drawToBitmapData(camimage);
				workimage.draw(camimage,mirrorMat);
			}
			
			// show cursors
			cursors.removeChildren();
			if (blobs.length>0) {
				for (i=0;i<blobs.length;i++) {
					var c:Candidato=new Candidato();
					cursors.addChild(c);
					var p:Point=(blobs[i] as Point);
					c.x=p.x*camera.width;
					c.y=p.y*camera.height;
					
					if (i==0 && blobs.length==1) { // solo al primer puntero detectado
						// applicar homografia
						if (homo!=null) {
							var res:Point=homo.applyHomographyTo(new Point(p.x,p.y));
							if (res!=null) {
								var refcursor:Referencia=new Referencia();
								refcursor.x=res.x*camera.width;
								refcursor.y=res.y*camera.height;
								cursors.addChild(refcursor);
							}
						} // apply homo
					}
				} // for each
			} // show cursors
			
			// show textline info
			var s:String="(Q/A)Blur:"+blurvalue+"   (W/S)Cont:"+v+"   (E/D)Bri:"+o+"   (R/F)Smin:"+minSize+"   (T/G)Smax:"+maxSize+"          connected:"+(clientSockets.length)+"          "+((blobs.length==1)?"*":" ")+"detected:"+blobs.length;
			textline.text=s;
			
			// enviar blobs a los clientes conectados
			sendBlobs();
			
		} //analizarImagen

		
		public function tecla(e:KeyboardEvent=null) {
			var incr:uint=10;
			if (e.keyCode==Keyboard.Q || e.keyCode==Keyboard.A || e.keyCode==Keyboard.W || e.keyCode==Keyboard.S || e.keyCode==Keyboard.E || e.keyCode==Keyboard.D
																|| e.keyCode==Keyboard.R || e.keyCode==Keyboard.F || e.keyCode==Keyboard.T || e.keyCode==Keyboard.G) {
				incr=10;
				if (e.ctrlKey) incr*=10;
				if (e.shiftKey) incr/=10;
				if (e.keyCode==Keyboard.Q) blurvalue+=0.5;
				if (e.keyCode==Keyboard.A) blurvalue-=0.5;
				if (e.keyCode==Keyboard.W) v+=0.1*incr;
				if (e.keyCode==Keyboard.S) v-=0.1*incr;
				if (e.keyCode==Keyboard.E) o+=incr;
				if (e.keyCode==Keyboard.D) o-=incr;
				if (e.keyCode==Keyboard.R) minSize+=1;
				if (e.keyCode==Keyboard.F) minSize-=1;
				if (e.keyCode==Keyboard.T) maxSize+=1;
				if (e.keyCode==Keyboard.G) maxSize-=1;
				shared.data.b=blurvalue;
				shared.data.v=v;
				shared.data.o=o;
				shared.data.min=minSize;
				shared.data.max=maxSize;
				shared.flush();
				blur.blurX=blur.blurY=blurvalue;
				setColorMatrixFilter(v,o);
			}
			
			if (e.keyCode==Keyboard.NUMBER_1 || e.keyCode==Keyboard.NUMBER_2 || e.keyCode==Keyboard.NUMBER_3 || e.keyCode==Keyboard.NUMBER_4) {
				for (var i:uint=0;i<calibrationCursor.length;i++) calibrationCursor[i].gotoAndStop(1);
				selectedCursor=null;
				var rawCursor:Candidato=null;
				if (cursors.numChildren>0 && blobs.length==1) {
					rawCursor = (cursors.getChildAt(0) as Candidato);
				}
				
				if (e.keyCode==Keyboard.NUMBER_1) {
					if (e.ctrlKey && rawCursor!=null) {
						referencePoints[0]=new Point(rawCursor.x/camera.width,rawCursor.y/camera.height);
						calibrationCursor[0].x=rawCursor.x;
						calibrationCursor[0].y=rawCursor.y;
					}
					selectedCursor=calibrationCursor[0];
				}
				if (e.keyCode==Keyboard.NUMBER_2) {
					if (e.ctrlKey && rawCursor!=null) {
						referencePoints[1]=new Point(rawCursor.x/camera.width,rawCursor.y/camera.height);
						calibrationCursor[1].x=rawCursor.x;
						calibrationCursor[1].y=rawCursor.y;
					}
					selectedCursor=calibrationCursor[1];
				}
				if (e.keyCode==Keyboard.NUMBER_3) {
					if (e.ctrlKey && rawCursor!=null) {
						referencePoints[2]=new Point(rawCursor.x/camera.width,rawCursor.y/camera.height);
						calibrationCursor[2].x=rawCursor.x;
						calibrationCursor[2].y=rawCursor.y;
					}
					selectedCursor=calibrationCursor[2];
				}
				if (e.keyCode==Keyboard.NUMBER_4) {
					if (e.ctrlKey && rawCursor!=null) {
						referencePoints[3]=new Point(rawCursor.x/camera.width,rawCursor.y/camera.height);
						calibrationCursor[3].x=rawCursor.x;
						calibrationCursor[3].y=rawCursor.y;
					}
					selectedCursor=calibrationCursor[3];
				}
					
				if (e.ctrlKey && rawCursor!=null) {
					shared.data.ref1=referencePoints[0];
					shared.data.ref2=referencePoints[1];
					shared.data.ref3=referencePoints[2];
					shared.data.ref4=referencePoints[3];
					shared.flush();
					homo=FMatrix.homography(calibrationPoints,referencePoints);
				}
				
				if (selectedCursor!=null) selectedCursor.gotoAndStop(2);
			}
			
			if (e.keyCode==Keyboard.UP || e.keyCode==Keyboard.DOWN || e.keyCode==Keyboard.LEFT || e.keyCode==Keyboard.RIGHT) {
				if (selectedCursor!=null) {
					incr=10;
					if (e.ctrlKey) incr*=10;
					if (e.shiftKey) incr/=10;
					var finalPos:Point=new Point(selectedCursor.x, selectedCursor.y);
					if (e.keyCode==Keyboard.UP) finalPos.y-=incr;
					if (e.keyCode==Keyboard.DOWN) finalPos.y+=incr;
					if (e.keyCode==Keyboard.LEFT) finalPos.x-=incr;
					if (e.keyCode==Keyboard.RIGHT) finalPos.x+=incr;
					selectedCursor.x=finalPos.x; selectedCursor.y=finalPos.y;
					
					if (selectedCursor==calibrationCursor[0]) {
						referencePoints[0]=new Point(selectedCursor.x/camera.width,selectedCursor.y/camera.height);
						shared.data.ref1=referencePoints[0];
						shared.flush();
					}
					if (selectedCursor==calibrationCursor[1]) {
						referencePoints[1]=new Point(selectedCursor.x/camera.width,selectedCursor.y/camera.height);
						shared.data.ref2=referencePoints[1];
						shared.flush();
					}
					if (selectedCursor==calibrationCursor[2]) {
						referencePoints[2]=new Point(selectedCursor.x/camera.width,selectedCursor.y/camera.height);
						shared.data.ref3=referencePoints[2];
						shared.flush();
					}
					if (selectedCursor==calibrationCursor[3]) {
						referencePoints[3]=new Point(selectedCursor.x/camera.width,selectedCursor.y/camera.height);
						shared.data.ref4=referencePoints[3];
						shared.flush();
					}
					homo=FMatrix.homography(calibrationPoints,referencePoints);
				}
			}

			if (e.keyCode==Keyboard.SPACE) {
				referencesView.visible=!referencesView.visible;
			}
			
			if (e.keyCode==Keyboard.C) {
				if (e.ctrlKey) {
					// save Cam image as "mask image"
					camera.drawToBitmapData(clipimage);
					clipimage.applyFilter(clipimage, clipimage.rect, zeroPoint, blur);
					clipimage.applyFilter(clipimage, clipimage.rect, zeroPoint, lightadjust);
					var ba:ByteArray = PNGEncoder.encode(clipimage);
					var file:File = new File(File.applicationDirectory.resolvePath("clip.png").nativePath);
					var stream:FileStream=new FileStream();
					stream.open(file, FileMode.WRITE);
					stream.writeBytes(ba);
					stream.close()
				} else showCleanCam=!showCleanCam;
			}
			if (e.keyCode==Keyboard.M) {
				mirrored=!mirrored;
				mirrorMat.identity();
				if (mirrored) {
					mirrorMat.scale(-1,1);
					mirrorMat.translate(camera.width,0);
				}
				shared.data.mirror=mirrored;
				shared.flush();
			}
			
			if (e.keyCode==Keyboard.R && e.ctrlKey) {
				shared.clear();
				shared.flush();
				// must exit to reinit
				NativeApplication.nativeApplication.exit();
			}
			if (e.keyCode==Keyboard.ESCAPE) NativeApplication.nativeApplication.exit();
			if (e.keyCode==Keyboard.ENTER) {
				if (stage.displayState!=StageDisplayState.NORMAL) {
					stage.displayState=StageDisplayState.NORMAL;
				} else {
					stage.displayState=StageDisplayState.FULL_SCREEN_INTERACTIVE;
				}
			}
		}
		
		
		
		// --------------------------------------------------------------------------------------------- SERVER
		
			/*
			// CLIENT SERVER CONNECTION - Sample
			//Create socket and attach event listeners 
			socket = new Socket(); 
			socket.addEventListener( Event.CONNECT, connectionMade ); 
			socket.addEventListener( Event.CLOSE, connectionClosed ); 
			socket.addEventListener( IOErrorEvent.IO_ERROR, socketFailure ); 
			socket.addEventListener( SecurityErrorEvent.SECURITY_ERROR, securityError ); 
			socket.addEventListener( ProgressEvent.SOCKET_DATA, dataReceived );
			socket.connect( "127.0.0.1", 8080 ); //Try to connect
			private function connectionMade( event:Event ):void { 
				socket.writeUTFBytes( "BEGIN\n" ); 
				socket.flush();
			}
			//*/
		
		public function serverConnect(e:ServerSocketConnectEvent):void {
			trace("CLIENT CONNECTED");
			//e.socket.addEventListener( ProgressEvent.SOCKET_DATA, dataReceived ); 
			e.socket.addEventListener( Event.CLOSE, clientDisconnect );
			clientSockets.push(e.socket); // You can now read and write data from the socket instance
			
		}
		
		public function clientDisconnect(e:Event) {
			trace("CLIENT DISCONNECTED");
			//e.target.removeEventListener( ProgressEvent.SOCKET_DATA, dataReceived ); 
			e.target.removeEventListener( Event.CLOSE, clientDisconnect );
			clientSockets.removeAt(clientSockets.lastIndexOf(e.target));
		}
		
		public function sendBlobs() {
			if (homo==null) return;	// no data
			
			// construir cadena de datos a enviar
			var data:Array=new Array();
			var punto:Object;
			//var p:Point;
			for (var i:uint=0;i<blobs.length;i++) {
				//p=(blobs[i] as Point);
				var res:Point=homo.applyHomographyTo(blobs[i]);
				punto=new Object();
				punto.y=res.y;
				punto.x=res.x;
				data.push(punto);
			}
			var sendobj:Object=new Object();
			sendobj.blobs=data;
			var jsondata:String=JSON.stringify(sendobj);
			
			// enviar a todos
			for (i=0;i<clientSockets.length;i++) {
				var s:Socket=(clientSockets[i] as Socket);
				s.writeUTFBytes(jsondata+"\n\r");
				s.flush();
			}
										
		}
		
		
		/*
		public function dataReceived(e:ProgressEvent=null) {
			while(clientSocket.bytesAvailable>0) {
				var byte:int=clientSocket.readByte();
				if (byte!=13) {
					var temp:String=String.fromCharCode(byte);
					//trace("<< "+temp);
					lastMessage+=temp;
				} else {
					trace("SPLASH: "+lastMessage);
					lanzamiento(lastMessage);
					lastMessage="";
				}
			}
		}
		//*/
		
		
	}	// class
	
}	// packager
