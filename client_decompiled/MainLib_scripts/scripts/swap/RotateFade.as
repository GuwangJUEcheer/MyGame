package swap
{
   import gs.TweenLite;
   
   public class RotateFade extends Swappable
   {
      
      public var _nowTimeGone:Number;
      
      private var _tl:TweenLite;
      
      private var _numCycle:int;
      
      public function RotateFade()
      {
         super();
         this._numCycle = 2;
      }
      
      public function get numCycle() : uint
      {
         return this._numCycle;
      }
      
      public function get nowTimeGone() : Number
      {
         return this._nowTimeGone;
      }
      
      override protected function initSwap() : void
      {
         this._numCycle = 2;
         super.initSwap();
      }
      
      public function set nowTimeGone(param1:Number) : void
      {
         this._nowTimeGone = param1;
         target1.alpha = 1 - this._nowTimeGone / duration;
         target2.alpha = this._nowTimeGone / duration;
         target1.rotation = this.numCycle * 360 * this._nowTimeGone / duration;
         target2.rotation = this.numCycle * 360 - this.numCycle * 360 * this._nowTimeGone / duration;
      }
      
      public function set numCycle(param1:uint) : void
      {
         this._numCycle = param1;
      }
      
      override public function start() : void
      {
         super.start();
         _container.addChildAt(_target2,_container.getChildIndex(_target1) + 1);
         _container.swapChildren(_target1,_target2);
         _target2.x = _target1.x;
         _target2.y = _target1.y;
         this.nowTimeGone = 0;
         if(this._tl != null)
         {
            TweenLite.removeTween(this._tl);
            this._tl = null;
         }
         this._tl = TweenLite.to(this,_duration / 1000,{
            "nowTimeGone":duration,
            "onComplete":this.end
         });
         _isSwapping = true;
      }
      
      override public function end() : void
      {
         if(this._tl != null)
         {
            TweenLite.removeTween(this._tl);
            this._tl = null;
         }
         _isSwapping = false;
         this.removeTarget1();
         _target2.alpha = 1;
         target2.rotation = 0;
         super.end();
      }
      
      protected function removeTarget1() : void
      {
         if(_container.contains(_target1))
         {
            _container.removeChild(_target1);
         }
      }
   }
}

