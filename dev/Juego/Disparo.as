package  {
	
	import com.greensock.TweenNano;
	import flash.display.MovieClip;
	import flash.events.Event;
	
	
	public class Disparo extends MovieClip {
		
		public var puntos:Number=0;
		
		public function Disparo() {
			// constructor code
			addEventListener(Event.ADDED_TO_STAGE,init);
			scaleX=scaleY=0;
		}
		
		public function init(e:Event=null) {
			TweenNano.to(this,1,{x:(stage.stageWidth/2), y:(stage.stageHeight/2), scaleX:3, scaleY:3, alpha:0, onComplete:fin});
		}
		
		public function fin() {
			if (parent!=null && parent!=null) {
				(parent as SpaceInvaders).temblar(puntos);
				(parent as MovieClip).removeChild(this);
			}
		}
	
	}
	
}
