package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.skills.effects.num.ColorNumber;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.Graphics;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import gs.TweenLite;
   
   public class LianZhanMC extends Sprite
   {
      
      private var blockTime:int = 15000;
      
      public var maskMC:MovieClip;
      
      public var progressBar:Sprite;
      
      private var cn:ColorNumber;
      
      private var _parent:DisplayObjectContainer;
      
      private var _lianZhanText:DisplayObject;
      
      private var lianzhanObj:Object;
      
      public var bgMC:MovieClip;
      
      private var pastTime:int = 0;
      
      public function LianZhanMC()
      {
         super();
         this.maskMC = new UISwfMovieClipAgent("UISwf_LianZhan_Skin",true).mcIgnoreLoading;
         this.bgMC = new UISwfMovieClipAgent("UISwf_LianZhan_Skin",true).mcIgnoreLoading;
         this._lianZhanText = BaseUtil.getImageText(CN.LIAN_ZHAN);
         this._lianZhanText.x = 34.5;
         this._lianZhanText.y = 48;
         this.progressBar = new Sprite();
         this.progressBar.x = 165;
         var _loc1_:Graphics = this.progressBar.graphics;
         _loc1_.beginFill(0,1);
         _loc1_.drawRect(0,0,165,136);
         _loc1_.endFill();
         this.progressBar.mask = this.maskMC;
         addChild(this.bgMC);
         addChild(this.progressBar);
         addChild(this.maskMC);
         addChild(this._lianZhanText);
         this.mouseChildren = false;
         this.mouseEnabled = false;
      }
      
      public function setPrecent(param1:Number) : void
      {
         this.progressBar.x = this.progressBar.width * (param1 - 1);
      }
      
      public function setCount(param1:int) : void
      {
         if(!this.lianzhanObj)
         {
            this.lianzhanObj = ImgUtil.getImg("Etc","Lianzhan");
         }
         var _loc2_:int = int(param1 / 100);
         var _loc3_:int = int(this.lianzhanObj["interval"][_loc2_]);
         this.blockTime = _loc3_;
         this.pastTime = 0;
         API.lianzhanHandler.count = param1;
         if(this.cn)
         {
            removeChild(this.cn);
         }
         this.cn = new ColorNumber(param1,ColorNumber.NoRed0);
         this.cn.y = this.cn.height + 20;
         this.cn.x = 10;
         this.cn.width *= 2;
         this.cn.height *= 2;
         TweenLite.to(this.cn,0.5,{
            "width":this.cn.width / 2,
            "height":this.cn.height / 2,
            "onComplete":this.completeHandler
         });
         addChildAt(this.cn,numChildren);
         this.setVisible(true);
      }
      
      public function setParent(param1:DisplayObjectContainer) : void
      {
         this._parent = param1;
      }
      
      public function setVisible(param1:Boolean) : void
      {
         if(param1)
         {
            this.setPrecent(1);
            if(!this._parent.contains(this))
            {
               this._parent.addChild(this);
            }
         }
         else if(this._parent.contains(this))
         {
            this._parent.removeChild(this);
            API.lianzhanHandler.count = 0;
         }
      }
      
      private function completeHandler() : void
      {
      }
      
      public function tick(param1:int) : void
      {
         if(!this.parent)
         {
            return;
         }
         this.pastTime += param1;
         var _loc2_:int = this.blockTime - this.pastTime;
         if(_loc2_ > 0)
         {
            this.setPrecent(_loc2_ * 1 / this.blockTime);
         }
         else
         {
            this.setVisible(false);
         }
      }
   }
}

