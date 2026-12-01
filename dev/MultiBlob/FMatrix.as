package  {
	import flash.geom.Point;
	
	public class FMatrix {

		protected var w:Number, h:Number;
		protected var elem:Array=null;
		
		public function FMatrix(width:Number=4,height:Number=4) {
			// constructor code
			w=width;
			h=height;
			elem=new Array();
			for (var i:int=0;i<height;i++) { // x (column)
				var row:Array=new Array();
				for (var j:int=0;j<width;j++) { // y (row)
					row.push((i==j)?1:0);
				}
				elem.push(row);
			}
		}
		
		public static function fromArray(values:Array):FMatrix {
			var m:FMatrix=new FMatrix();
			m._fromArray(values);
			return m;
		}
		
		protected function _fromArray(values:Array):void {
			w=-1; h=-1;
			elem=new Array();
			if (values!=null) {
				h=values.length;
				for (var i:int=0;i<h;i++) {
					var row:Array=(values[i] as Array);
					if (row!=null) {
						if (w<row.length) w=row.length;
					} else {
						var n:Number=(values[i] as Number);
						if (w<1) w=1;
						row=new Array();
						row.push(n);
					}
					elem.push(row);
				}
			}
		}
		
		public static function fromVector(values:Array):FMatrix {
			// 1 row matrix
			var m:FMatrix=new FMatrix(values.length,1);
			for (var i:int=0;i<m.w;i++) m.set(i,0,values[i] as Number);
			return m;
		}
		
		public static function fromPoint(point:Point):FMatrix {
			return FMatrix.fromVector([point.x, point.y]);
		}
		
		public function asPoint():Point {
			var p:Point=null;
			if (h>0 && w>1) {
				p=new Point(this.elem[0][0], this.elem[0][1]);
			}
			return p;
		}
		
		public function get width ():Number {
			return w;
		}
		public function get height ():Number {
			return h;
		}
		
		public function get (x:Number=0,y:Number=0):Number {
			var ret:Number=Number.NaN;
			if (x>=0 && x<w && y>=0 && y<h) {
				var row:Array=elem[y];
				if (x<row.length) ret=row[x];
			}
			return ret;
		}
		
		public function set (x:Number=0,y:Number=0,value:Number=0):void {
			if (x>=0 && x<w && y>=0 && y<h) {
				elem[y][x]=value;
			}
		}
		
		public function getRow(y:Number) {
			var ret:Array=null;
			if (y>=0 && y<h) {
				ret=elem[y];
			}
			return ret;
		}
		
		public function setRow(y:Number=0,row:Array=null):void {
			if (y>=0 && y<h) {
				elem[y]=row;
				if (w<row.length) w=row.length;
			}
		}
		
		public function toString():String {
			var out:String="";
			for (var i:int=0;i<h;i++) {
				var line:String="";
				for (var j:int=0;j<w;j++) {
					if (line.length>0) line=line+",\t\t";
					line=(line+elem[i][j]);
				}
				if (out.length>0) out=out+"\n";
				out=out+line;
			}
			return out;
		}
		
		// --------------------- operaciones
		public function dot(b:FMatrix):FMatrix {
			var ret:FMatrix=null;
			var a:FMatrix=this;
			if (a.w==b.h) {
				ret=new FMatrix(b.w,a.h);
				for (var i:int=0;i<a.h;i++) {
					for (var j:int=0;j<b.w;j++) {
						var t:Number=0;
						for (var k:int=0;k<a.w;k++) {
							t+=(a.elem[i][k]*b.elem[k][j]);
						}
						ret.elem[i][j]=t;
					}
				}
			}
			return ret;
		}
		
		public function det():Number {
			var ret:Number=Number.NaN;
			if (w==h) { // solo las matrices cuadradas tienen determinante
				if (w==1) {
					ret=(elem[0][0] as Number);
				} else if (w==2) {
					ret=(elem[0][0]*elem[1][1])-(elem[0][1]*elem[1][0]);
				} else if (w==3) {
					var d1:Number=elem[0][0]*((elem[1][1]*elem[2][2])-(elem[1][2]*elem[2][1]));
					var d2:Number=elem[0][1]*((elem[1][2]*elem[2][0])-(elem[1][0]*elem[2][2]));
					var d3:Number=elem[0][2]*((elem[1][0]*elem[2][1])-(elem[1][1]*elem[2][0]));
					ret=d1+d2+d3;
				} else if (w==4) {
					var a1:Number=(elem[2][2]*elem[3][3])-(elem[2][3]*elem[3][2]);
					var a2:Number=(elem[2][1]*elem[3][3])-(elem[2][3]*elem[3][1]);
					var a3:Number=(elem[2][1]*elem[3][2])-(elem[2][2]*elem[3][1]);
					var a4:Number=(elem[2][0]*elem[3][3])-(elem[2][3]*elem[3][0]);
					var a5:Number=(elem[2][0]*elem[3][2])-(elem[2][2]*elem[3][0]);
					var a6:Number=(elem[2][0]*elem[3][1])-(elem[2][1]*elem[3][0]);
					var t1:Number=elem[0][0]*((elem[1][1]*a1)-(elem[1][2]*a2)+(elem[1][3]*a3));
					var t2:Number=elem[0][1]*((elem[1][2]*a4)-(elem[1][0]*a1)-(elem[1][3]*a5));
					var t3:Number=elem[0][2]*((elem[1][0]*a2)-(elem[1][1]*a4)+(elem[1][3]*a6));
					var t4:Number=elem[0][3]*((elem[1][1]*a5)-(elem[1][0]*a3)-(elem[1][2]*a6));
					ret=t1+t2+t3+t4;
				} else if (w>4) {
					// usar metodo general
				}
			}
			return ret;
		}
		
		public function adj():FMatrix {
			var m:FMatrix=null;
			if (w==h) { // solo calcular adjuntas de matrices cuadradas
				if (w==1) {
					m=this; // misma matriz
				} else if (w==2) {
					m=new FMatrix(w,h);
					m.elem[0][0]=this.elem[1][1];
					m.elem[0][1]=-this.elem[1][0];
					m.elem[1][0]=-this.elem[0][1];
					m.elem[1][1]=this.elem[0][0];
				} else if (w==3) {
					m=new FMatrix(w,h);
					m.elem[0][0]=((this.elem[1][1]*this.elem[2][2])-(this.elem[1][2]*this.elem[2][1]));
					m.elem[0][1]=((this.elem[1][2]*this.elem[2][0])-(this.elem[1][0]*this.elem[2][2]));
					m.elem[0][2]=((this.elem[1][0]*this.elem[2][1])-(this.elem[1][1]*this.elem[2][0]));
					m.elem[1][0]=((this.elem[0][2]*this.elem[2][1])-(this.elem[0][1]*this.elem[2][2]));
					m.elem[1][1]=((this.elem[0][0]*this.elem[2][2])-(this.elem[0][2]*this.elem[2][0]));
					m.elem[1][2]=((this.elem[0][1]*this.elem[2][0])-(this.elem[0][0]*this.elem[2][1]));
					m.elem[2][0]=((this.elem[0][1]*this.elem[1][2])-(this.elem[0][2]*this.elem[1][1]));
					m.elem[2][1]=((this.elem[0][2]*this.elem[1][0])-(this.elem[0][0]*this.elem[1][2]));
					m.elem[2][2]=((this.elem[0][0]*this.elem[1][1])-(this.elem[0][1]*this.elem[1][0]));
				} else if (w==4) {
					m=new FMatrix(w,h);
					var a1:Number=(elem[2][2]*elem[3][3])-(elem[2][3]*elem[3][2]);
					var a2:Number=(elem[2][1]*elem[3][3])-(elem[2][3]*elem[3][1]);
					var a3:Number=(elem[2][1]*elem[3][2])-(elem[2][2]*elem[3][1]);
					var a4:Number=(elem[2][0]*elem[3][3])-(elem[2][3]*elem[3][0]);
					var a5:Number=(elem[2][0]*elem[3][2])-(elem[2][2]*elem[3][0]);
					var a6:Number=(elem[2][0]*elem[3][1])-(elem[2][1]*elem[3][0]);
					var b1:Number=(elem[0][2]*elem[1][3])-(elem[0][3]*elem[1][2]);
					var b2:Number=(elem[0][1]*elem[1][3])-(elem[0][3]*elem[1][1]);
					var b3:Number=(elem[0][1]*elem[1][2])-(elem[0][2]*elem[1][1]);
					var b4:Number=(elem[0][0]*elem[1][3])-(elem[0][3]*elem[1][0]);
					var b5:Number=(elem[0][0]*elem[1][2])-(elem[0][2]*elem[1][0]);
					var b6:Number=(elem[0][0]*elem[1][1])-(elem[0][1]*elem[1][0]);
					m.elem[0][0]=(elem[1][1]*a1)-(elem[1][2]*a2)+(elem[1][3]*a3);
					m.elem[0][1]=(elem[1][2]*a4)-(elem[1][0]*a1)-(elem[1][3]*a5);
					m.elem[0][2]=(elem[1][0]*a2)-(elem[1][1]*a4)+(elem[1][3]*a6);
					m.elem[0][3]=(elem[1][1]*a5)-(elem[1][0]*a3)-(elem[1][2]*a6);
					m.elem[1][0]=(-elem[0][1]*a1)+(elem[0][2]*a2)-(elem[0][3]*a3);
					m.elem[1][1]=(-elem[0][2]*a4)+(elem[0][0]*a1)+(elem[0][3]*a5);
					m.elem[1][2]=(-elem[0][0]*a2)+(elem[0][1]*a4)-(elem[0][3]*a6);
					m.elem[1][3]=(-elem[0][1]*a5)+(elem[0][0]*a3)+(elem[0][2]*a6);
					m.elem[2][0]=(elem[3][1]*b1)-(elem[3][2]*b2)+(elem[3][3]*b3);
					m.elem[2][1]=(elem[3][2]*b4)-(elem[3][0]*b1)-(elem[3][3]*b5);
					m.elem[2][2]=(elem[3][0]*b2)-(elem[3][1]*b4)+(elem[3][3]*b6);
					m.elem[2][3]=(elem[3][1]*b5)-(elem[3][0]*b3)-(elem[3][2]*b6);
					m.elem[3][0]=(-elem[2][1]*b1)+(elem[2][2]*b2)-(elem[2][3]*b3);
					m.elem[3][1]=(-elem[2][2]*b4)+(elem[2][0]*b1)+(elem[2][3]*b5);
					m.elem[3][2]=(-elem[2][0]*b2)+(elem[2][1]*b4)-(elem[2][3]*b6);
					m.elem[3][3]=(-elem[2][1]*b5)+(elem[2][0]*b3)+(elem[2][2]*b6);
				} else if (w>4) {
					// usar metodo general
				};
			}
import flash.geom.Point;

 // if w==h
			return m;
		}
		
		public function inv():FMatrix {
			var m:FMatrix=null;
			if (w==h) { // solo calcular inversas de matrices cuadradas
				if (w==1) {
					if (this.elem[0][0]==0) return null; // no tiene inversa
					m=new FMatrix(w,h);
					m.elem[0][0]=1.0/this.elem[0][0];
				} else if (w==2) {
					var det:Number=(elem[0][0]*elem[1][1])-(elem[0][1]*elem[1][0]);
					if (det==0) return null; // no tiene inversa
					var invdet:Number=1.0/det;
					m=new FMatrix(w,h);
					m.elem[0][0]=elem[1][1]*invdet;
					m.elem[0][1]=-elem[0][1]*invdet;
					m.elem[1][0]=-elem[1][0]*invdet;
					m.elem[1][1]=elem[0][0]*invdet;
				} else if (w==3) {
					var d1:Number=elem[0][0]*((elem[1][1]*elem[2][2])-(elem[1][2]*elem[2][1]));
					var d2:Number=elem[0][1]*((elem[1][2]*elem[2][0])-(elem[1][0]*elem[2][2]));
					var d3:Number=elem[0][2]*((elem[1][0]*elem[2][1])-(elem[1][1]*elem[2][0]));
					var df:Number=d1+d2+d3;
					if (df==0) return null; // no tiene inversa
					var invdf:Number=1.0/df;
					m=new FMatrix(w,h);
					m.elem[0][0]=((elem[1][1]*elem[2][2])-(elem[1][2]*elem[2][1]))*invdf;
					m.elem[0][1]=((elem[0][2]*elem[2][1])-(elem[0][1]*elem[2][2]))*invdf;
					m.elem[0][2]=((elem[0][1]*elem[1][2])-(elem[0][2]*elem[1][1]))*invdf;
					m.elem[1][0]=((elem[1][2]*elem[2][0])-(elem[1][0]*elem[2][2]))*invdf;
					m.elem[1][1]=((elem[0][0]*elem[2][2])-(elem[0][2]*elem[2][0]))*invdf;
					m.elem[1][2]=((elem[0][2]*elem[1][0])-(elem[0][0]*elem[1][2]))*invdf;
					m.elem[2][0]=((elem[1][0]*elem[2][1])-(elem[1][1]*elem[2][0]))*invdf;
					m.elem[2][1]=((elem[0][1]*elem[2][0])-(elem[0][0]*elem[2][1]))*invdf;
					m.elem[2][2]=((elem[0][0]*elem[1][1])-(elem[0][1]*elem[1][0]))*invdf;
				} else if (w==4) {
					var a1:Number=(elem[2][2]*elem[3][3])-(elem[2][3]*elem[3][2]);
					var a2:Number=(elem[2][1]*elem[3][3])-(elem[2][3]*elem[3][1]);
					var a3:Number=(elem[2][1]*elem[3][2])-(elem[2][2]*elem[3][1]);
					var a4:Number=(elem[2][0]*elem[3][3])-(elem[2][3]*elem[3][0]);
					var a5:Number=(elem[2][0]*elem[3][2])-(elem[2][2]*elem[3][0]);
					var a6:Number=(elem[2][0]*elem[3][1])-(elem[2][1]*elem[3][0]);
					var dt1:Number=elem[0][0]*((elem[1][1]*a1)-(elem[1][2]*a2)+(elem[1][3]*a3));
					var dt2:Number=elem[0][1]*((-elem[1][0]*a1)+(elem[1][2]*a4)-(elem[1][3]*a5));
					var dt3:Number=elem[0][2]*((elem[1][0]*a2)-(elem[1][1]*a4)+(elem[1][3]*a6));
					var dt4:Number=elem[0][3]*((-elem[1][0]*a3)+(elem[1][1]*a5)-(elem[1][2]*a6));
					var dt:Number=dt1+dt2+dt3+dt4;
					if (dt==0) return null; // no tiene inversa
					var invdt:Number=1.0/dt;
					m=new FMatrix(w,h);
					var b1:Number=(elem[0][2]*elem[1][3])-(elem[0][3]*elem[1][2]);
					var b2:Number=(elem[0][1]*elem[1][3])-(elem[0][3]*elem[1][1]);
					var b3:Number=(elem[0][1]*elem[1][2])-(elem[0][2]*elem[1][1]);
					var b4:Number=(elem[0][0]*elem[1][3])-(elem[0][3]*elem[1][0]);
					var b5:Number=(elem[0][0]*elem[1][2])-(elem[0][2]*elem[1][0]);
					var b6:Number=(elem[0][0]*elem[1][1])-(elem[0][1]*elem[1][0]);
					
					m.elem[0][0]=((+elem[1][1]*a1)-(elem[1][2]*a2)+(elem[1][3]*a3))*invdt;
					m.elem[0][1]=((-elem[0][1]*a1)+(elem[0][2]*a2)-(elem[0][3]*a3))*invdt;
					m.elem[0][2]=((+elem[3][1]*b1)-(elem[3][2]*b2)+(elem[3][3]*b3))*invdt;
					m.elem[0][3]=((-elem[2][1]*b1)+(elem[2][2]*b2)-(elem[2][3]*b3))*invdt;
					m.elem[1][0]=((-elem[1][0]*a1)+(elem[1][2]*a4)-(elem[1][3]*a5))*invdt;
					m.elem[1][1]=((+elem[0][0]*a1)-(elem[0][2]*a4)+(elem[0][3]*a5))*invdt;
					m.elem[1][2]=((-elem[3][0]*b1)+(elem[3][2]*b4)-(elem[3][3]*b5))*invdt;
					m.elem[1][3]=((+elem[2][0]*b1)-(elem[2][2]*b4)+(elem[2][3]*b5))*invdt;
					m.elem[2][0]=((+elem[1][0]*a2)-(elem[1][1]*a4)+(elem[1][3]*a6))*invdt;
					m.elem[2][1]=((-elem[0][0]*a2)+(elem[0][1]*a4)-(elem[0][3]*a6))*invdt;
					m.elem[2][2]=((+elem[3][0]*b2)-(elem[3][1]*b4)+(elem[3][3]*b6))*invdt;
					m.elem[2][3]=((-elem[2][0]*b2)+(elem[2][1]*b4)-(elem[2][3]*b6))*invdt;
					m.elem[3][0]=((-elem[1][0]*a3)+(elem[1][1]*a5)-(elem[1][2]*a6))*invdt;
					m.elem[3][1]=((+elem[0][0]*a3)-(elem[0][1]*a5)+(elem[0][2]*a6))*invdt;
					m.elem[3][2]=((-elem[3][0]*b3)+(elem[3][1]*b5)-(elem[3][2]*b6))*invdt;
					m.elem[3][3]=((+elem[2][0]*b3)-(elem[2][1]*b5)+(elem[2][2]*b6))*invdt;
					
				} else if (w>4) {
					// usar metodo general
				}
			}
			return m;
		}
		
		// -------------------------------------------------- static Op (utils)
		public static function homography(Ppoints:Vector.<Point>, Cpoints:Vector.<Point>):FMatrix {
			var m:FMatrix=null;
			if (Ppoints.length==4 && Cpoints.length==4) {
				// Construct P & C matrixes
				var P:FMatrix=new FMatrix(2,4);
				var C:FMatrix=new FMatrix(4,4);
				for (var i:int=0;i<4;i++) {
					P.elem[i][0]=Ppoints[i].x;
					P.elem[i][1]=Ppoints[i].y;
					C.elem[i][0]=Cpoints[i].x*Cpoints[i].y;
					C.elem[i][1]=Cpoints[i].x;
					C.elem[i][2]=Cpoints[i].y;
					C.elem[i][3]=1;
				}
				// get Transform Matix (P=CxT => T=Cinv x P)
				var inv:FMatrix=C.inv();
				if (inv==null) return null; // inversa nula, no hay homografia posible
				m=inv.dot(P);
			}
			return m;
		}
		
		public function applyHomographyTo(c:Point):Point {
			var cm:FMatrix=FMatrix.fromVector([c.x*c.y,c.x,c.y,1]);
			var r:FMatrix=cm.dot(this);
			return r.asPoint();
		}
		
	}
	
}
