package com.mxw.skills.effects.num
{
   import com.mxw.common.gameCommon.display.MCFromDatDefine;
   import com.mxw.common.gameCommon.utils.DisplayUtil;
   import flash.display.MovieClip;
   
   public class ColorNumber extends MovieClip
   {
      
      public static const NoRed0:String = "NoRed0";
      
      public static const NoRed1:String = "NoRed1";
      
      public static const NoBlue0:String = "NoBlue0";
      
      public static const NoBlue1:String = "NoBlue1";
      
      public static const NoCri0:String = "NoCri0";
      
      public static const NoCri1:String = "NoCri1";
      
      public static const NoViolet0:String = "NoViolet0";
      
      public static const NoViolet1:String = "NoViolet1";
      
      protected var container:MovieClip;
      
      public var pause:Boolean = false;
      
      protected var num:int;
      
      protected var speed:int = 100;
      
      private var loadingSwf:MCFromDatDefine;
      
      protected var cells:Array = [];
      
      protected var gap:int = 0;
      
      protected var type:String;
      
      protected var dicts:Array = [null,"0","1","2","3","4","5","6","7","8","9","miss"];
      
      public function ColorNumber(param1:int, param2:String = "NoRed0")
      {
         super();
         this.num = param1;
         this.type = param2;
         this.container = new MovieClip();
         addChild(this.container);
         this.draw();
      }
      
      protected function addCell(param1:String) : void
      {
         var _loc3_:MCFromDatDefine = null;
         var _loc2_:Number = 0;
         if(this.cells.length > 0)
         {
            _loc2_ = (this.cells[this.cells.length - 1] as MovieClip).getRect(this).right + this.gap;
         }
         _loc3_ = new MCFromDatDefine(this.type);
         _loc3_.frame = this.dicts.indexOf(param1);
         this.container.addChild(_loc3_);
         _loc3_.x = _loc2_ - _loc3_.getRect(this).left;
         this.cells.push(_loc3_);
         if(!this.loadingSwf)
         {
            this.loadingSwf = _loc3_;
            this.loadingSwf.onSwfLoaded = this.onSwfLoaded;
         }
      }
      
      protected function draw() : void
      {
         var _loc1_:MCFromDatDefine = null;
         var _loc2_:String = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         DisplayUtil.removeAllChildren(this.container);
         this.cells = [];
         if(this.num == 0)
         {
            _loc1_ = new MCFromDatDefine(this.type);
            _loc1_.frame = this.dicts.indexOf("miss");
            this.container.addChild(_loc1_);
         }
         else
         {
            _loc2_ = this.num.toString();
            _loc3_ = _loc2_.length;
            _loc4_ = 0;
            while(_loc4_ < _loc3_)
            {
               _loc5_ = _loc2_.charAt(_loc4_);
               this.addCell(_loc5_);
               _loc4_++;
            }
         }
         this.container.x = -this.container.width / 2;
      }
      
      private function onSwfLoaded() : void
      {
         this.draw();
         this.loadingSwf.onSwfLoaded = null;
      }
      
      public function tick(param1:int) : void
      {
         if(this.pause)
         {
            return;
         }
         var _loc2_:int = this.speed * param1 / 1000;
         this.y -= _loc2_;
         this.alpha -= 1 * param1 / 1000;
         if(this.alpha <= 0)
         {
            this.parent.removeChild(this);
            this.pause = true;
         }
      }
   }
}

