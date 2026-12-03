package com.mxw.uifl.biguan
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.uifl.base.controls.Box;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class BiGuanWindow extends MWindow
   {
      
      private var hourLable:MLabel;
      
      private var hourBg:Sprite;
      
      private var regardTf:TextField;
      
      private var minuteLable:MLabel;
      
      private var _line:Sprite;
      
      private var unlockTf:MLabel;
      
      private var shouyiWindow:ShouyiWindow;
      
      private var minuteTf:MLabel;
      
      private var cellBackground:Sprite;
      
      private var _zqGain:int;
      
      private var hourTf:MLabel;
      
      private var minuteBg:Sprite;
      
      private var curBiguanTimerTf:MLabel;
      
      private var _expGain:int;
      
      public function BiGuanWindow()
      {
         super();
         this.init();
      }
      
      private function newMLabel() : void
      {
         this.unlockTf = BaseUtil.getLabel(CN.BIGUAN_ZIDONG_KAIQI,16777215,true);
         this.setMLabel(this.unlockTf,20,44,235);
         this.curBiguanTimerTf = BaseUtil.getLabel(CN.BIGUAN_WINDOW_CUR_TIMER,16777215);
         this.setMLabel(this.curBiguanTimerTf,18,74,99);
         this.hourLable = BaseUtil.getLabel(CN.BIGUAN_WINDOW_HOUR,16777215);
         this.setMLabel(this.hourLable,155,74,29);
         this.minuteLable = BaseUtil.getLabel(CN.BIGUAN_WINDOW_MINUTE,16777215);
         this.setMLabel(this.minuteLable,228,74,31);
         this.hourTf = BaseUtil.getLabel("",16777215);
         this.setMLabel(this.hourTf,115,74,38);
         this.minuteTf = BaseUtil.getLabel("",16777215);
         this.setMLabel(this.minuteTf,188,74,38);
         var _loc1_:Box = new Box();
         _loc1_.x = 18;
         _loc1_.y = 97;
         _loc1_.setSize(238,40);
         addChild(_loc1_);
         this.regardTf = new TextField();
         this.regardTf.wordWrap = true;
         this.regardTf.multiline = true;
         this.regardTf.width = 238;
         this.regardTf.htmlText = CN.BIGUAN_QINGZHUYI;
         this.regardTf.height = 40;
         this.regardTf.height = this.regardTf.textHeight + 6;
         this.regardTf.filters = BaseUtil.getGlowFilter();
         this.regardTf.mouseEnabled = this.regardTf.selectable = false;
         _loc1_.addContentChild(this.regardTf);
      }
      
      private function formatTimer(param1:int) : void
      {
         var _loc2_:Number = param1 / 3600;
         var _loc3_:Number = Math.floor(_loc2_);
         var _loc4_:Number = _loc2_ - _loc3_;
         this.hourTf.text = "" + _loc3_;
         this.minuteTf.text = "" + Math.floor(_loc4_ * 60);
      }
      
      private function init() : void
      {
         this.newBackground();
         title = CN.BIGUAN_WINDOW_TITLE;
         this.newMLabel();
         this.shouyiWindow = new ShouyiWindow();
         this.shouyiWindow.x = 11;
         this.shouyiWindow.y = 136;
         addChild(this.shouyiWindow);
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         super.onCloseBtnClick(null);
         if(API.ui.content.lingquShouyi)
         {
            API.ui.content.lingquShouyi.onCloseBtnClick(null);
         }
      }
      
      private function setMLabel(param1:MLabel, param2:int, param3:int, param4:int, param5:int = 18) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      private function newBackground() : void
      {
         background = new MWindow_background();
         background.width = 267;
         background.height = 274;
         addChild(background);
         titleTextField = new TextField();
         addChild(titleTextField);
         closeBtn = new MWindowCloseBtnF();
         addChild(closeBtn);
         this.cellBackground = new MYellow_background();
         this.cellBackground.x = 6;
         this.cellBackground.y = 39;
         this.cellBackground.width = background.width - 12;
         this.cellBackground.height = 230;
         addChild(this.cellBackground);
         this._line = new LineHPicF();
         this._line.x = 11;
         this._line.y = 66;
         this._line.width = 245;
         this._line.height = 2;
         addChild(this._line);
         this.hourBg = new MTextInput_background();
         this.hourBg.x = 114;
         this.hourBg.y = 74;
         this.hourBg.width = 40;
         this.hourBg.height = 21;
         addChild(this.hourBg);
         this.minuteBg = new MTextInput_background();
         this.minuteBg.x = 186;
         this.minuteBg.y = 74;
         this.minuteBg.width = 40;
         this.minuteBg.height = 21;
         addChild(this.minuteBg);
      }
      
      public function setData(param1:int, param2:int, param3:int, param4:int) : void
      {
         this._expGain = param2;
         this._zqGain = param3;
         this.shouyiWindow.setData(param2,param3);
         this.formatTimer(param1);
      }
   }
}

