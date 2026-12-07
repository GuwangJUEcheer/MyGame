package com.mxw.uifl.controls.muyedazhan
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.skills.effects.num.ColorNumber;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import gs.TweenLite;
   
   public class MuYeZhanLianZhanMC extends Sprite
   {
      
      private var _lianZhanText:DisplayObject;
      
      private var _bgMC:MovieClip;
      
      private var cn:ColorNumber;
      
      public function MuYeZhanLianZhanMC()
      {
         super();
         this._bgMC = new UISwfMovieClipAgent("UISwf_LianZhan_Skin",true).mcIgnoreLoading;
         addChild(this._bgMC);
         this._lianZhanText = BaseUtil.getImageText(CN.LIAN_ZHAN);
         this._lianZhanText.x = 34.5;
         this._lianZhanText.y = 48;
         addChild(this._lianZhanText);
         this.mouseChildren = this.mouseEnabled = false;
      }
      
      private function completeHandler() : void
      {
      }
      
      public function setCount(param1:int) : void
      {
         if(this.cn)
         {
            removeChild(this.cn);
         }
         this.cn = new ColorNumber(param1,ColorNumber.NoRed0);
         this.cn.y = this.cn.height + 20;
         this.cn.x = 10;
         this.cn.width *= 2;
         this.cn.height *= 2;
         addChildAt(this.cn,numChildren);
         TweenLite.to(this.cn,0.5,{
            "width":this.cn.width / 2,
            "height":this.cn.height / 2,
            "onComplete":this.completeHandler
         });
      }
   }
}

