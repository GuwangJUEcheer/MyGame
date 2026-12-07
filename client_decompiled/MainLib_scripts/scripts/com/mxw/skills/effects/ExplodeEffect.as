package com.mxw.skills.effects
{
   import com.mxw.common.gameCommon.display.MCFromDatDefine;
   import com.mxw.common.gameCommon.utils.MathAD;
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import flash.geom.Rectangle;
   
   public class ExplodeEffect implements IEffect
   {
      
      protected static const Explode_Class_Name:Array = ["Effect_MaiExplode_0","Effect_MaiExplode_1","Effect_MaiExplode_2"];
      
      protected var boundRect:Rectangle;
      
      protected var interval:int;
      
      protected var effects:Array = [];
      
      protected var count:int;
      
      protected var duration:int;
      
      protected var _allEnd:Boolean = false;
      
      protected var start:int;
      
      protected var createTime:int = 150;
      
      private var _movie:Sprite;
      
      protected var pastTime:int = 0;
      
      public function ExplodeEffect(param1:int, param2:int, param3:int, param4:int, param5:Rectangle)
      {
         super();
         this.count = param1;
         this.duration = param2;
         this.interval = param3;
         this.start = param4;
         this.boundRect = param5.clone();
         this._movie = new Sprite();
      }
      
      public static function getExplodeEffectSmall() : ExplodeEffect
      {
         return new ExplodeEffect(8,500,50,0,new Rectangle(-150,-150,300,300));
      }
      
      public static function getExplodeEffectBig() : ExplodeEffect
      {
         return new ExplodeEffect(25,500,50,0,new Rectangle(-250,-250,500,500));
      }
      
      public function tick(param1:int) : void
      {
         var _loc2_:MCFromDatDefine = null;
         if(!this._allEnd)
         {
            this.pastTime += param1;
            while(this.pastTime > this.createTime && this.pastTime < this.start + this.duration)
            {
               this.createEffects();
               this.createTime += this.interval;
            }
            for each(_loc2_ in this.effects)
            {
               if(_loc2_.actionEnd())
               {
                  this.removeEffect(_loc2_);
               }
            }
            if(this.pastTime > this.start + this.duration && this.effects.length == 0)
            {
               this._allEnd = true;
               EffectHandler.getInstance().remove(this);
            }
         }
      }
      
      protected function createEffects() : void
      {
         var _loc2_:MCFromDatDefine = null;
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
            this.effects.push(_loc2_);
            this._movie.addChild(_loc2_);
            _loc1_++;
         }
      }
      
      public function get movieDO() : DisplayObjectContainer
      {
         return this._movie;
      }
      
      protected function removeEffect(param1:MCFromDatDefine) : void
      {
         this._movie.removeChild(param1);
         this.effects.splice(this.effects.indexOf(param1),1);
      }
      
      protected function createOneEffect() : MCFromDatDefine
      {
         var _loc1_:String = Explode_Class_Name[MathAD.rnd(0,Explode_Class_Name.length - 1)];
         var _loc2_:MCFromDatDefine = new MCFromDatDefine(_loc1_);
         _loc2_.autoTick = true;
         _loc2_.fps = 100;
         _loc2_.once = true;
         return _loc2_;
      }
   }
}

