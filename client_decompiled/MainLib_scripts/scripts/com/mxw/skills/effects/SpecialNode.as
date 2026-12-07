package com.mxw.skills.effects
{
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.utils.MathAD;
   import flash.display.MovieClip;
   import flash.geom.Rectangle;
   
   public class SpecialNode
   {
      
      public var container:MovieClip;
      
      protected var interval:int;
      
      public var boundRect:Rectangle;
      
      protected var count:int;
      
      protected var effects:Array = [];
      
      protected var duration:int;
      
      protected var _allEnd:Boolean = false;
      
      protected var start:int;
      
      protected var effectTypeCount:int;
      
      protected var createTime:int = 150;
      
      protected var data:Object;
      
      protected var pastTime:int;
      
      public function SpecialNode()
      {
         super();
      }
      
      public function tick(param1:int) : void
      {
         var _loc2_:FrameQueueAnimation = null;
         if(Boolean(this.data) && !this._allEnd)
         {
            this.pastTime += param1;
            while(this.pastTime > this.createTime && this.pastTime < this.start + this.duration)
            {
               this.createEffects();
               this.createTime += this.interval;
            }
            for each(_loc2_ in this.effects)
            {
               _loc2_.tick(param1);
               if(_loc2_.actionEnd())
               {
                  this.removeEffect(_loc2_);
               }
            }
            if(this.pastTime > this.start + this.duration && this.effects.length == 0)
            {
               this._allEnd = true;
            }
         }
      }
      
      protected function calculate() : void
      {
         var _loc1_:String = null;
         this.count = this.data.count;
         this.duration = this.data.duration;
         this.interval = this.data.interval;
         this.start = this.data.start;
         this.effectTypeCount = 0;
         for(_loc1_ in this.data)
         {
            if(!isNaN(parseInt(_loc1_)))
            {
               ++this.effectTypeCount;
            }
         }
      }
      
      public function setData(param1:Object) : void
      {
         this.data = param1;
         this.calculate();
      }
      
      protected function createEffects() : void
      {
         var _loc2_:FrameQueueAnimation = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc1_:int = 0;
         while(_loc1_ < this.count)
         {
            _loc2_ = this.createOneEffect();
            _loc3_ = MathAD.rnd(this.boundRect.left,this.boundRect.right);
            _loc4_ = MathAD.rnd(this.boundRect.top,this.boundRect.bottom);
            _loc2_.x = _loc3_;
            _loc2_.y = _loc4_;
            this.container.addChild(_loc2_);
            this.effects.push(_loc2_);
            _loc1_++;
         }
      }
      
      protected function removeEffect(param1:FrameQueueAnimation) : void
      {
         param1.stop();
         this.container.removeChild(param1);
         this.effects.splice(this.effects.indexOf(param1),1);
      }
      
      public function get allEnd() : Boolean
      {
         return this._allEnd;
      }
      
      protected function createOneEffect() : FrameQueueAnimation
      {
         var _loc1_:Object = this.data[MathAD.rnd(0,this.effectTypeCount - 1)];
         var _loc2_:FrameQueueAnimation = new FrameQueueAnimation();
         _loc2_.data = _loc1_;
         return _loc2_;
      }
   }
}

