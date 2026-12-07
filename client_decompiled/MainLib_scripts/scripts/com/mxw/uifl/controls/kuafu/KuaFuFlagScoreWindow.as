package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.managers.DepthManager;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.GradientTextField;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.utils.StyleUtil;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.text.TextFormat;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class KuaFuFlagScoreWindow extends MWindow
   {
      
      private var _lanDuiContainer:Sprite;
      
      private var _timeId:int;
      
      private var _huangDuiScore:Sprite;
      
      private var _lanDuiScore:Sprite;
      
      private var _huangDuiContainer:Sprite;
      
      public function KuaFuFlagScoreWindow()
      {
         super();
         isDrag = false;
         mouseChildren = mouseEnabled = false;
         isRespondESCKey = false;
         this.createChildren();
         this.alpha = 0;
      }
      
      public function updateScore(param1:int, param2:int) : void
      {
         DepthManager.bringToTop(this);
         BaseUtil.removeAllChild(this._huangDuiScore);
         BaseUtil.removeAllChild(this._lanDuiScore);
         var _loc3_:Sprite = this.getNumberIcon(param1 / 10);
         var _loc4_:Sprite = this.getNumberIcon(param1 % 10);
         _loc4_.x = _loc3_.width;
         this._huangDuiScore.addChild(_loc3_);
         this._huangDuiScore.addChild(_loc4_);
         this._huangDuiScore.x = (this._huangDuiContainer.width - this._huangDuiScore.width) / 2;
         var _loc5_:Sprite = this.getNumberIcon(param2 / 10);
         var _loc6_:Sprite = this.getNumberIcon(param2 % 10);
         _loc6_.x = _loc5_.width;
         this._lanDuiScore.filters = [StyleUtil.getHueFilter(160)];
         this._lanDuiScore.addChild(_loc5_);
         this._lanDuiScore.addChild(_loc6_);
         this._lanDuiScore.x = (this._lanDuiContainer.width - this._lanDuiScore.width) / 2;
         this.showEffect();
      }
      
      override public function setLocationCenter(param1:Boolean = true, param2:Boolean = true) : void
      {
         y = Math.round(param2 ? Config.STAGE_HEIGHT >> 1 : y);
         if(_subWindow)
         {
            _subWindow.x = Config.STAGE_WIDTH - width - _subWindow.width >> 1;
            x = _subWindow.x + _subWindow.width + 1;
            _subWindow.y = y;
         }
         else
         {
            x = Math.round(param1 ? Config.STAGE_WIDTH >> 1 : x);
         }
      }
      
      override public function resize() : void
      {
         this.setLocationCenter(true,false);
         y = 60;
      }
      
      private function getNumberIcon(param1:int) : Sprite
      {
         switch(param1)
         {
            case 0:
               return new Number0F();
            case 1:
               return new Number1F();
            case 2:
               return new Number2F();
            case 3:
               return new Number3F();
            case 4:
               return new Number4F();
            case 5:
               return new Number5F();
            case 6:
               return new Number6F();
            case 7:
               return new Number7F();
            case 8:
               return new Number8F();
            case 9:
               return new Number9F();
            default:
               return null;
         }
      }
      
      private function hideEffect() : void
      {
         clearTimeout(this._timeId);
         addEventListener(Event.ENTER_FRAME,this.hideEffectHandler);
      }
      
      private function createChildren() : void
      {
         var _loc4_:GradientTextField = null;
         var _loc5_:GradientTextField = null;
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.size = 18;
         _loc1_.bold = true;
         _loc1_.font = LangUtil.get("COMMON_FONT");
         var _loc2_:GradientTextField = new GradientTextField(0,_loc1_);
         _loc2_.x = -18;
         _loc2_.colors = [16573928,16253980];
         _loc2_.text = "VS";
         addChild(_loc2_);
         this._huangDuiContainer = new MYellow_background();
         this._huangDuiContainer.width = 60;
         this._huangDuiContainer.height = 30;
         addChild(this._huangDuiContainer);
         this._lanDuiContainer = new MYellow_background();
         this._lanDuiContainer.width = 60;
         this._lanDuiContainer.height = 30;
         addChild(this._lanDuiContainer);
         var _loc3_:TextFormat = new TextFormat();
         _loc3_.size = 18;
         _loc3_.bold = true;
         _loc4_ = new GradientTextField(0,_loc3_);
         _loc4_.text = LangUtil.get("KUAFU3V3_HUANGDUI");
         addChild(_loc4_);
         _loc5_ = new GradientTextField(0,_loc3_);
         _loc5_.colors = [3856108,28081];
         _loc5_.text = LangUtil.get("KUAFU3V3_LANDUI");
         addChild(_loc5_);
         this._huangDuiContainer.x = _loc2_.x - this._huangDuiContainer.width - 8;
         this._huangDuiContainer.y = _loc4_.y + 24;
         _loc2_.y = this._huangDuiContainer.y + 3;
         if(_loc4_.width > this._huangDuiContainer.width)
         {
            _loc4_.x = this._huangDuiContainer.x - (_loc4_.width - this._huangDuiContainer.width);
         }
         else
         {
            _loc4_.x = this._huangDuiContainer.x + (this._huangDuiContainer.width - _loc4_.width) / 2;
         }
         this._lanDuiContainer.x = _loc2_.x + 30;
         this._lanDuiContainer.y = this._huangDuiContainer.y;
         if(_loc5_.width > this._lanDuiContainer.width)
         {
            _loc5_.x = this._lanDuiContainer.x - (_loc4_.width - this._lanDuiContainer.width);
         }
         else
         {
            _loc5_.x = this._lanDuiContainer.x + (this._lanDuiContainer.width - _loc4_.width) / 2;
         }
         this._huangDuiScore = new Sprite();
         this._huangDuiContainer.addChild(this._huangDuiScore);
         this._lanDuiScore = new Sprite();
         this._lanDuiContainer.addChild(this._lanDuiScore);
         this._huangDuiScore.y = this._lanDuiScore.y = 7;
      }
      
      private function showEffectHandler(param1:Event) : void
      {
         this.alpha += 0.03;
         if(this.alpha >= 1)
         {
            removeEventListener(Event.ENTER_FRAME,this.showEffectHandler);
            this._timeId = setTimeout(this.hideEffect,3000);
         }
      }
      
      private function showEffect() : void
      {
         clearTimeout(this._timeId);
         removeEventListener(Event.ENTER_FRAME,this.hideEffectHandler);
         if(alpha < 1)
         {
            addEventListener(Event.ENTER_FRAME,this.showEffectHandler);
         }
         else
         {
            this._timeId = setTimeout(this.hideEffect,3000);
         }
      }
      
      private function hideEffectHandler(param1:Event) : void
      {
         this.alpha -= 0.03;
         if(this.alpha <= 0)
         {
            removeEventListener(Event.ENTER_FRAME,this.hideEffectHandler);
         }
      }
   }
}

