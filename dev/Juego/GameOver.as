package  {
	
	import com.greensock.TweenNano;
	import flash.display.MovieClip;
	import flash.events.Event;
	import flash.events.MouseEvent;
	
	
	public class GameOver extends MovieClip {
		
		
		public function GameOver() {
			// constructor code
			gameover.scaleX=gameover.scaleY=0;
			yourscore.alpha=score.alpha=0;
			bReset.visible=false;
			addEventListener(Event.ADDED_TO_STAGE,init);
		}
		
		public function init(e:Event=null) {
			removeEventListener(Event.ADDED_TO_STAGE, init);
			TweenNano.to(gameover, 0.5, {scaleX:1, scaleY:1} );
			//TweenNano.to(yourscore, 1, {alpha:1} );
			//TweenNano.to(score, 1, {alpha:1} );
			//TweenNano.delayedCall(2,enableReset);
		}
		
		public function enableReset() {
			bReset.visible=true;
			bReset.addEventListener(MouseEvent.MOUSE_OVER, pulsar);
		}
		
		public function pulsar(e:Event) {
			var p:SpaceInvaders =(parent as SpaceInvaders);
			//p.removeChild(this);
			p.jugar();
		}
	}
	
}
