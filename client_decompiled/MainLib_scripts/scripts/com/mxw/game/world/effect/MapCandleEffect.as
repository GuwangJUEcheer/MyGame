package com.mxw.game.world.effect
{
   import com.mxw.common.gameCommon.config.Config;
   import flash.display.GradientType;
   import flash.display.Sprite;
   import flash.geom.Matrix;
   
   public class MapCandleEffect extends Sprite
   {
      
      private const RANGE_WIDTH:int = 250;
      
      private var _sourceX:Number;
      
      private var _sourceY:Number;
      
      public function MapCandleEffect()
      {
         super();
         mouseChildren = mouseEnabled = false;
      }
      
      public function updateEffect(param1:Number, param2:Number) : void
      {
         if(this._sourceX == param1 && this._sourceY == param2)
         {
            return;
         }
         this._sourceX = param1;
         this._sourceY = param2;
         graphics.clear();
         graphics.beginFill(0);
         graphics.drawRect(0,0,Config.STAGE_WIDTH,Config.SCREEN_HEIGHT);
         graphics.drawCircle(param1,param2,this.RANGE_WIDTH);
         graphics.endFill();
         var _loc3_:Matrix = new Matrix();
         _loc3_.translate(param1,param2);
         graphics.beginGradientFill(GradientType.RADIAL,[0,0,0,0],[0,0.8,0.9,1],[0,60,70,80],_loc3_);
         graphics.drawCircle(param1,param2,this.RANGE_WIDTH);
         graphics.endFill();
      }
   }
}

