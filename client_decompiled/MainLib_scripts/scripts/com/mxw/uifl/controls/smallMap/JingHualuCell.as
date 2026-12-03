package com.mxw.uifl.controls.smallMap
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.tools.PicTool;
   import com.mxw.uifl.base.controls.MCell;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   
   public class JingHualuCell extends MCell
   {
      
      private var bg:Sprite;
      
      private var itemdId:int;
      
      private var _skinLoader:UISwfMovieClipAgent;
      
      public function JingHualuCell()
      {
         super();
         this.init();
      }
      
      private function init() : void
      {
         var _loc1_:MovieClip = null;
         if(this.bg)
         {
            while(this.bg.numChildren > 0)
            {
               this.bg.removeChildAt(0);
            }
         }
         this.bg = new Sprite();
         this.bg.graphics.beginFill(65280,0);
         this.bg.graphics.drawRect(0,0,44,44);
         this.bg.graphics.endFill();
         addChild(this.bg);
         this._skinLoader = new UISwfMovieClipAgent("UISwf_JingHua_Icon",true);
         _loc1_ = this._skinLoader.mcIgnoreLoading;
         if(this._skinLoader.content)
         {
            if(_loc1_)
            {
               _loc1_.x = Math.round(44 - _loc1_.width >> 1);
               _loc1_.y = Math.round(44 - _loc1_.height >> 1);
            }
         }
         this.bg.addChild(_loc1_);
      }
      
      private function updateSkin() : void
      {
         var _loc1_:MovieClip = null;
         if(this.bg)
         {
            while(this.bg.numChildren > 0)
            {
               this.bg.removeChildAt(0);
            }
         }
         _loc1_ = PicTool.getItemPic(this.itemdId,PicTool.ICON);
         if(_loc1_)
         {
            _loc1_.x = Math.round(44 - _loc1_.width >> 1);
            _loc1_.y = Math.round(44 - _loc1_.height >> 1);
         }
         this.bg.addChild(_loc1_);
      }
      
      override public function setCellValue(param1:*) : void
      {
         this.itemdId = param1;
         this.updateSkin();
      }
   }
}

