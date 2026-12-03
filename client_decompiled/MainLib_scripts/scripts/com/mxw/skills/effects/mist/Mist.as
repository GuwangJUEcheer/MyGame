package com.mxw.skills.effects.mist
{
   import com.mxw.common.gameCommon.display.FrameQueueAnimation;
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.data.skill.MistSpawnInfo;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import flash.display.MovieClip;
   import flash.geom.Rectangle;
   
   public class Mist extends MovieClip
   {
      
      protected var effects:Array = [];
      
      protected var tileTypeCount:int;
      
      protected var _data:Object;
      
      protected var count:int = 10;
      
      protected var boundRect:Rectangle;
      
      protected var mistInfo:MistSpawnInfo;
      
      public function Mist(param1:MistSpawnInfo)
      {
         super();
         this.mistInfo = param1;
         this.boundRect = param1.rect;
         var _loc2_:int = param1.sourceSkillId;
         var _loc3_:int = param1.sourceSkillLevel;
         this._data = SkillDataTool.getTileData(_loc2_,_loc3_);
         this.createEffects();
      }
      
      public static function from(param1:MistSpawnInfo) : Mist
      {
         return new Mist(param1);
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
            addChild(_loc2_);
            this.effects.push(_loc2_);
            _loc1_++;
         }
      }
      
      protected function calculate() : void
      {
         var _loc1_:String = null;
         this.tileTypeCount = 0;
         for(_loc1_ in this._data)
         {
            if(!isNaN(parseInt(_loc1_)))
            {
               ++this.tileTypeCount;
            }
         }
      }
      
      protected function createOneEffect() : FrameQueueAnimation
      {
         var _loc1_:Object = this._data[MathAD.rnd(0,this.tileTypeCount - 1)];
         var _loc2_:FrameQueueAnimation = new FrameQueueAnimation();
         _loc2_.data = _loc1_;
         return _loc2_;
      }
   }
}

