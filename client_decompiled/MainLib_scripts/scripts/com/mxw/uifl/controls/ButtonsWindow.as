package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.ProgramButton;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.controls.familly.ProgressView;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.events.BiGuanWindowEvent;
   import com.mxw.uifl.events.ShuangxiuWindowEvent;
   import com.mxw.uifl.events.XinfaWindowEvent;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   public class ButtonsWindow extends MWindow
   {
      
      private var buttons:Array = [];
      
      private var _btnPanel:Sprite;
      
      private var loader:UISwfMovieClipAgent;
      
      public function ButtonsWindow()
      {
         super();
         this.init();
      }
      
      private function onClickBiguanBtn() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.ui.content.showLingquPane();
         var _loc1_:BiGuanWindowEvent = new BiGuanWindowEvent(BiGuanWindowEvent.BIGUAN_GAIN);
         EventManager.dispatchEvent(_loc1_);
      }
      
      public function setToolTip() : void
      {
         var _loc1_:uint = 0;
         while(_loc1_ < this.buttons.length)
         {
            switch(int(this.buttons[_loc1_].name))
            {
               case 0:
                  MToolTipText.createToolTip(PopUpMananger.stage,this.buttons[_loc1_],CN.SHUANG_XIU_BTN_TIP);
                  break;
               case 1:
                  break;
               case 2:
                  MToolTipText.createToolTip(PopUpMananger.stage,this.buttons[_loc1_],CN.GUA_JI_BTN_TIP);
                  break;
               case 3:
                  MToolTipText.createToolTip(PopUpMananger.stage,this.buttons[_loc1_],CN.XIU_XING_BTN_TIP);
            }
            _loc1_++;
         }
      }
      
      private function onClickGuajiBtn() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.ui.content.reverseDisplay(UIConfig.GUA_JI_SETTING_WINDOW);
      }
      
      private function onClickXinfaBtn() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         var _loc1_:XinfaWindowEvent = new XinfaWindowEvent(XinfaWindowEvent.XINFA_DAKAI);
         EventManager.dispatchEvent(_loc1_);
      }
      
      private function createButton(param1:Number, param2:Number, param3:int, param4:String) : ProgramButton
      {
         var _loc5_:ProgramButton = null;
         _loc5_ = new ProgramButton();
         _loc5_.style = {"upSkin":"UISwf_ButtonsWindow_Btn"};
         _loc5_.x = param1;
         _loc5_.y = param2;
         _loc5_.name = "" + param3;
         _loc5_.text = param4;
         _loc5_.width = UIConfig.btn_width_two;
         _loc5_.tf.y = (_loc5_.height - _loc5_.tf.height) / 2;
         this._btnPanel.addChild(_loc5_);
         _loc5_.addEventListener(MouseEvent.CLICK,this.clickBtnHandler,false,0,true);
         return _loc5_;
      }
      
      private function init() : void
      {
         isRespondESCKey = false;
         this._btnPanel = new Sprite();
         this._btnPanel.x = UIConfig.BORDER_GAP;
         this._btnPanel.y = UIConfig.BORDER_GAP;
         addChild(this._btnPanel);
         this.loader = new UISwfMovieClipAgent("UISwf_ButtonsWindow_Btn",true);
         if(this.loader.content)
         {
            this.onComplete(null);
         }
         else
         {
            ProgressView.showProgress(this);
            this.loader.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.onComplete);
         }
      }
      
      private function setPage(param1:int) : void
      {
         switch(param1)
         {
            case 0:
               this.onClickShuangxiuBtn();
               break;
            case 1:
               this.onClickXinfaBtn();
               break;
            case 2:
               this.onClickGuajiBtn();
               break;
            case 3:
               this.onClickBiguanBtn();
         }
      }
      
      private function clickBtnHandler(param1:MouseEvent) : void
      {
         var _loc2_:int = int((param1.currentTarget as ProgramButton).name);
         this.setPage(_loc2_);
      }
      
      private function onComplete(param1:Event) : void
      {
         if(param1)
         {
            ProgressView.hideProgress(this);
            this.loader.mcIgnoreLoading.removeEventListener(Event.COMPLETE,this.onComplete);
         }
         this.buttons.push(this.createButton(-90,-65,0,CN.SHUANG_XIU));
         this.buttons.push(this.createButton(-70,-30,1,CN.XIN_FA));
         this.buttons.push(this.createButton(30,-30,2,CN.GUA_JI));
         this.buttons.push(this.createButton(50,-65,3,CN.XIU_XING));
         this.setToolTip();
      }
      
      private function onClickShuangxiuBtn() : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         if(API.ui.content.selectPlayerWindowInShuangxiuWindow)
         {
            API.ui.content.selectPlayerWindowInShuangxiuWindow.onCloseBtnClick(null);
            return;
         }
         var _loc1_:ShuangxiuWindowEvent = new ShuangxiuWindowEvent(ShuangxiuWindowEvent.DAKAI_SHUANGXIU_WINDOW);
         EventManager.dispatchEvent(_loc1_);
      }
   }
}

