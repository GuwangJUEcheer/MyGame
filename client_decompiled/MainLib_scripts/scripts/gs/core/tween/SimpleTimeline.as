package gs.core.tween
{
   public class SimpleTimeline extends Tweenable
   {
      
      public var autoRemoveChildren:Boolean;
      
      protected var _lastChild:Tweenable;
      
      protected var _firstChild:Tweenable;
      
      public function SimpleTimeline(param1:Object = null)
      {
         super(0,param1);
      }
      
      override public function renderTime(param1:Number, param2:Boolean = false, param3:Boolean = false) : void
      {
         var _loc6_:Number = NaN;
         var _loc7_:Tweenable = null;
         var _loc4_:Tweenable = _firstChild;
         var _loc5_:Number = this.cachedTime;
         this.cachedTotalTime = this.cachedTime = param1;
         while(_loc4_ != null)
         {
            _loc7_ = _loc4_.nextNode;
            if(_loc4_.active || param1 >= _loc4_.startTime && !_loc4_.cachedPaused && _loc4_.cachedDuration != 0)
            {
               if(!_loc4_.cachedReversed)
               {
                  _loc4_.renderTime((param1 - _loc4_.startTime) * _loc4_.cachedTimeScale,param2,false);
               }
               else
               {
                  _loc6_ = _loc4_.cacheIsDirty ? _loc4_.totalDuration : _loc4_.cachedTotalDuration;
                  _loc4_.renderTime(_loc6_ - (param1 - _loc4_.startTime) * _loc4_.cachedTimeScale,param2,false);
               }
            }
            else if(_loc4_.cachedDuration == 0 && !_loc4_.cachedPaused && _loc4_.startTime > _loc5_ && _loc4_.startTime <= param1)
            {
               _loc4_.renderTime(0,param2,true);
            }
            _loc4_ = _loc7_;
         }
      }
      
      public function addChild(param1:Tweenable) : void
      {
         if(param1.timeline != null && !param1.gc)
         {
            param1.timeline.remove(param1,true);
         }
         param1.timeline = this;
         if(param1.gc)
         {
            param1.setEnabled(true,true);
         }
         if(_firstChild != null)
         {
            _firstChild.prevNode = param1;
            param1.nextNode = _firstChild;
         }
         else
         {
            param1.nextNode = null;
         }
         _firstChild = param1;
         param1.prevNode = null;
      }
      
      public function remove(param1:Tweenable, param2:Boolean = false) : void
      {
         if(!param1.gc && !param2)
         {
            param1.setEnabled(false,true);
         }
         if(param1.nextNode != null)
         {
            param1.nextNode.prevNode = param1.prevNode;
         }
         else if(_lastChild == param1)
         {
            _lastChild = param1.prevNode;
         }
         if(param1.prevNode != null)
         {
            param1.prevNode.nextNode = param1.nextNode;
         }
         else if(_firstChild == param1)
         {
            _firstChild = param1.nextNode;
         }
         param1.nextNode = param1.prevNode = null;
      }
      
      public function get rawTime() : Number
      {
         return this.cachedTotalTime;
      }
   }
}

