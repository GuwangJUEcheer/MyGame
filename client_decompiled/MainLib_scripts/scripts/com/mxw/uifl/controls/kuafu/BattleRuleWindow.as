package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.ShowShenQiPvpTime;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import flash.utils.getTimer;
   
   public class BattleRuleWindow extends MWindow
   {
      
      private var _ruleBtn:MButton3;
      
      private var _timer:Timer;
      
      private var _searchBtn:MButton3;
      
      private var _contentSkin:DisplayObject;
      
      private var _expandBtn:MButton3;
      
      private var _rulePanel:Sprite;
      
      private var _descField:TextArea2;
      
      private var _time:int = 0;
      
      private var _famillyJianPanel:ShowShenQiPvpTime;
      
      private var _titleSkin:DisplayObject;
      
      private var _openPackageBtn:MButton3;
      
      public function BattleRuleWindow()
      {
         super();
         isDestroy = isDrag = false;
         isRespondESCKey = false;
         this.createChildren();
      }
      
      private function timerHandler(param1:TimerEvent) : void
      {
         this._time = (getTimer() - KuaFuManager.getInstance().entetBattleTime) / 1000;
         this.updateRuleText();
      }
      
      private function onRemovedHandler(param1:Event) : void
      {
         this._famillyJianPanel.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedHandler);
         this._famillyJianPanel = null;
         this._descField.y = 0;
         this._contentSkin.height = 220;
         this._ruleBtn.y = this._contentSkin.height - this._ruleBtn.height - UIConfig.BORDER_GAP;
         this._searchBtn.y = this._openPackageBtn.y = this._ruleBtn.y;
      }
      
      private function openPackageHandler(param1:MouseEvent) : void
      {
         KuaFuManager.getInstance().showKuaFuPackageWindow();
      }
      
      private function clickRuleBtnHandler(param1:MouseEvent) : void
      {
         API.ui.content.reverseDisplay(UIConfig.KUA_FU_HELP_WINDOW);
      }
      
      private function createChildren() : void
      {
         this._titleSkin = new TrackerTitleSKin();
         this._titleSkin.width = 245;
         addChild(this._titleSkin);
         this._expandBtn = new BranchButton();
         this._expandBtn.addEventListener(MouseEvent.CLICK,this.clickExpandBtnHandler,false,0,true);
         addChild(this._expandBtn);
         this._expandBtn.y = 2;
         this._expandBtn.x = this._titleSkin.width - this._expandBtn.width - 4;
         this._expandBtn.selected = true;
         this._rulePanel = new Sprite();
         this._rulePanel.y = this._titleSkin.height;
         addChild(this._rulePanel);
         this._contentSkin = new ChatPane_background();
         this._contentSkin.width = this._titleSkin.width;
         this._contentSkin.height = 220;
         this._rulePanel.addChild(this._contentSkin);
         this._descField = new TextArea2();
         this._descField.hasGlow = true;
         this._descField.paddingH = this._descField.paddingV = 5;
         this._descField.width = this._titleSkin.width;
         this._descField.height = 350;
         this._rulePanel.addChild(this._descField);
         this._ruleBtn = BaseUtil.getButton(LangUtil.get("KUAFU_RULE_BUTTON_NAME"));
         this._ruleBtn.isScale9Grid = false;
         this._ruleBtn.width = UIConfig.btn_width_four;
         this._ruleBtn.y = this._contentSkin.height - this._ruleBtn.height - UIConfig.BORDER_GAP;
         this._ruleBtn.addEventListener(MouseEvent.CLICK,this.clickRuleBtnHandler);
         this._rulePanel.addChild(this._ruleBtn);
         this._searchBtn = BaseUtil.getButton(LangUtil.get("KUAFU_SHOUYI_BUTTON_NAME"));
         this._searchBtn.y = this._ruleBtn.y;
         this._searchBtn.isScale9Grid = false;
         this._searchBtn.width = UIConfig.btn_width_four;
         this._searchBtn.addEventListener(MouseEvent.CLICK,this.searchShouYiBtnHandler);
         this._rulePanel.addChild(this._searchBtn);
         this._openPackageBtn = BaseUtil.getButton(LangUtil.get("KUAFU_OPENPACKAGE_BUTTON_NAME"));
         this._openPackageBtn.y = this._ruleBtn.y;
         this._openPackageBtn.isScale9Grid = false;
         this._openPackageBtn.width = UIConfig.btn_width_six;
         this._openPackageBtn.addEventListener(MouseEvent.CLICK,this.openPackageHandler);
         this._rulePanel.addChild(this._openPackageBtn);
         this._ruleBtn.x = (this._contentSkin.width - this._ruleBtn.width - this._searchBtn.width - this._openPackageBtn.width - 20) / 2;
         this._searchBtn.x = this._ruleBtn.x + this._ruleBtn.width + 10;
         this._openPackageBtn.x = this._searchBtn.x + this._searchBtn.width + 10;
      }
      
      override public function onCloseBtnClick(param1:MouseEvent) : void
      {
         if(this._famillyJianPanel)
         {
            this._famillyJianPanel.destroy();
         }
         super.onCloseBtnClick(param1);
      }
      
      override public function initWindow() : void
      {
         super.initWindow();
         this._timer = new Timer(1000);
         this._timer.addEventListener(TimerEvent.TIMER,this.timerHandler);
         this._timer.start();
         this.updateRuleText();
      }
      
      private function searchShouYiBtnHandler(param1:MouseEvent) : void
      {
         KuaFuManager.getInstance().showKuaFuPackageWindow();
      }
      
      public function onOpenPvp_warfieldStat(param1:int, param2:String, param3:int) : void
      {
         if(!this._famillyJianPanel)
         {
            this._famillyJianPanel = new ShowShenQiPvpTime();
            this._famillyJianPanel.x = 5;
            this._famillyJianPanel.showKuaFuView();
            this._famillyJianPanel.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedHandler);
            this._rulePanel.addChild(this._famillyJianPanel);
         }
         this._famillyJianPanel.setData(param1,param2,param3);
         this._descField.y = param3 > 0 ? this._famillyJianPanel.height : this._famillyJianPanel.height - 20;
         this._contentSkin.height = 220 + this._descField.y;
         this._ruleBtn.y = this._contentSkin.height - this._ruleBtn.height - UIConfig.BORDER_GAP;
         this._searchBtn.y = this._openPackageBtn.y = this._ruleBtn.y;
      }
      
      private function clickExpandBtnHandler(param1:MouseEvent) : void
      {
         this._rulePanel.visible = !this._expandBtn.selected;
         this._expandBtn.selected = !this._expandBtn.selected;
      }
      
      public function updateRuleText() : void
      {
         var _loc1_:String = LangUtil.get("KUAFU_RULE_DESC");
         var _loc2_:int = KuaFuManager.getInstance().expRate;
         var _loc3_:int = KuaFuManager.getInstance().shenQiRate;
         var _loc4_:int = int(API.dataCenter.stats.level);
         var _loc5_:int = _loc4_ * _loc4_ * _loc3_ * _loc2_;
         var _loc6_:String = BaseUtil.getTimeString(this._time,true);
         _loc1_ = CN.replaceString(_loc1_,_loc3_,KuaFuManager.getInstance().shenQiPerson,_loc2_,_loc4_,"<font color=\'#ffffff\'>" + _loc5_ + "</font>",_loc4_ + " * " + _loc4_ + " * <font color=\'#FF5498\'>" + _loc3_ + "</font> * <font color=\'#ff9100\'>" + _loc2_ + "</font>",_loc6_);
         this._descField.htmlText = _loc1_;
      }
      
      override public function resize() : void
      {
         x = 2;
         y = 112;
      }
   }
}

