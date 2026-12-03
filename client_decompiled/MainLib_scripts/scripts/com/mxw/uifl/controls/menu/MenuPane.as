package com.mxw.uifl.controls.menu
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.KeyDef;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.enums.BeginUIEffectType;
   import com.mxw.uifl.api.IMenuPane;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.GuideTipPane;
   import com.mxw.uifl.controls.MessageTipPane2;
   import com.mxw.uifl.events.GuideTipPaneEvent;
   import com.mxw.uifl.events.MenuEvent;
   import com.mxw.uifl.utils.KeyUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.filters.GlowFilter;
   import flash.geom.Point;
   import flash.utils.Dictionary;
   import flash.utils.Timer;
   
   public class MenuPane extends Sprite implements IMenuPane
   {
      
      public var menuBg:Sprite;
      
      public var shopBtn:MButton3;
      
      private var guideTipPane:GuideTipPane;
      
      private var expToolTip:MToolTipText;
      
      private var btns:Array;
      
      public var questBtn:MButton3;
      
      public var arrowBtn:MButton3;
      
      public var charBtn:MButton3;
      
      public var troopBtn:MButton3;
      
      private var btnTips:Array;
      
      public var expBar:MBar;
      
      public var configBtn:MButton3;
      
      public var petBtn:MButton3;
      
      public var shortcutColumnPane:ShortcutColumnPane;
      
      private var _timer:Timer;
      
      public var itemBtn:MButton3;
      
      public var skillBtn:MButton3;
      
      private var _curSpeed:int = 3;
      
      public var familyBtn:MButton3;
      
      public var friendBtn:MButton3;
      
      public var breathPane1:BreathPane1;
      
      public var breathPane:BreathPane;
      
      private var canShowRightTip:Boolean = true;
      
      private var _curBlue:int = 6;
      
      public function MenuPane()
      {
         super();
         this.btns = [this.charBtn,this.itemBtn,this.skillBtn,this.petBtn,this.questBtn,this.troopBtn,this.friendBtn,this.familyBtn,this.shopBtn,this.configBtn];
         this.btnTips = [];
         var _loc1_:int = int(this.btns.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            MButton3(this.btns[_loc2_]).tf.multiline = false;
            MButton3(this.btns[_loc2_]).tf.wordWrap = false;
            MButton3(this.btns[_loc2_]).text = CN.MENU_NAMES[_loc2_];
            MButton3(this.btns[_loc2_]).textFilters = BaseUtil.getGlowFilter();
            MButton3(this.btns[_loc2_]).setAllStatsColor(14674160,14674160,14674160,14674160);
            this.btnTips.push(MToolTipText.createToolTip(PopUpMananger.stage,this.btns[_loc2_],CN.KEYBOARD_SHORTCUT_KEY));
            _loc2_++;
         }
         this.charBtn.addEventListener(MouseEvent.CLICK,this.__showCharWindow,false,0,true);
         this.itemBtn.addEventListener(MouseEvent.CLICK,this.__showItemFrame,false,0,true);
         this.skillBtn.addEventListener(MouseEvent.CLICK,this.__showSkillFrame,false,0,true);
         this.petBtn.addEventListener(MouseEvent.CLICK,this.__showPetWindow,false,0,true);
         this.questBtn.addEventListener(MouseEvent.CLICK,this.__showQuestWindow,false,0,true);
         this.troopBtn.addEventListener(MouseEvent.CLICK,this.__showTroopWindow,false,0,true);
         this.friendBtn.addEventListener(MouseEvent.CLICK,this.__showFriendWindow,false,0,true);
         this.familyBtn.addEventListener(MouseEvent.CLICK,this.__showFamilyWindow,false,0,true);
         this.shopBtn.addEventListener(MouseEvent.CLICK,this.__showCashShopWindow,false,0,true);
         this.configBtn.addEventListener(MouseEvent.CLICK,this.__showKeyboardFrame,false,0,true);
         this.breathPane1.visible = false;
         this.arrowBtn.addEventListener(MouseEvent.CLICK,this.__switchBreathPane,false,0,true);
      }
      
      public function refreshCharSkill() : void
      {
         this.shortcutColumnPane.refreshCharSkill();
      }
      
      public function setPetSkill(param1:Array) : void
      {
         this.shortcutColumnPane.setPetSkill(param1);
      }
      
      private function __switchBreathPane(param1:MouseEvent) : void
      {
         this.breathPane.visible = !this.breathPane.visible;
         this.breathPane1.visible = !this.breathPane.visible;
      }
      
      public function closeGuideTipPane(param1:int) : void
      {
         if(Boolean(this.guideTipPane) && param1 == this.guideTipPane.type)
         {
            if(contains(this.guideTipPane))
            {
               removeChild(this.guideTipPane);
            }
            this.guideTipPane = null;
         }
      }
      
      public function setToolTip(param1:Dictionary) : void
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         for(_loc2_ in param1)
         {
            if(Boolean(_loc2_ != 0) && Boolean(param1[_loc2_]) && param1[_loc2_].type == KeyDef.KEY_TYPE_UI)
            {
               _loc3_ = CN.KEYBOARD_SHORTCUT_KEY.substr(0,4) + "<font color=\"#00ff00\">" + KeyUtil.getKeyboardCellValue(int(_loc2_)).name + "</font>";
               _loc4_ = int(KeyDef.MENU_SHORTCUT_KEYS.length);
               _loc5_ = 0;
               while(_loc5_ < _loc4_)
               {
                  if(param1[_loc2_].action == KeyDef.MENU_SHORTCUT_KEYS[_loc5_])
                  {
                     MToolTipText(this.btnTips[_loc5_]).text = _loc3_;
                  }
                  _loc5_++;
               }
            }
         }
         this.breathPane.setToolTip(param1);
         this.breathPane1.setToolTip(param1);
         API.ui.content.smallMapWindow.setShortcutKeyText(param1);
         if(API.ui.content.systemConfigWindow)
         {
            API.ui.content.systemConfigWindow.setShortcutKeyText(param1);
         }
         API.ui.content.chatPane.setShortcutKeyText(param1);
      }
      
      public function __showCharWindow(param1:MouseEvent = null) : void
      {
         this.dispatchBtnEvent(UIConfig.CHAR_WINDOW_F);
      }
      
      public function dispatchDragEvent(param1:Dictionary) : void
      {
         this.shortcutColumnPane.dispatchDragEvent(param1);
      }
      
      override public function get height() : Number
      {
         return 101;
      }
      
      public function getEmptyCell() : Array
      {
         return this.shortcutColumnPane.getEmptyCell();
      }
      
      override public function get width() : Number
      {
         return this.menuBg.width;
      }
      
      public function __showFriendWindow(param1:MouseEvent = null) : void
      {
         this.dispatchBtnEvent(UIConfig.FRIEND_WINDOW);
      }
      
      private function onTimerHand(param1:TimerEvent) : void
      {
         this.friendBtn.filters = [new GlowFilter(16711680,1,this._curBlue,this._curBlue)];
         this._curBlue += this._curSpeed * 1;
         if(this._curBlue >= 25)
         {
            this._curSpeed *= -1;
         }
         if(this._curBlue <= 6)
         {
            this._curSpeed *= -1;
         }
      }
      
      private function dispatchBtnEvent(param1:String) : void
      {
         var _loc2_:MenuEvent = new MenuEvent(MenuEvent.UI_SET_WINDOW_VISIBLE);
         _loc2_.windowName = param1;
         dispatchEvent(_loc2_);
      }
      
      public function __showPetWindow(param1:MouseEvent = null) : void
      {
         this.dispatchBtnEvent(UIConfig.PET_WINDOW);
      }
      
      public function setShortcutKeyData(param1:Dictionary) : void
      {
         this.shortcutColumnPane.setData(param1);
      }
      
      public function __showTroopWindow(param1:MouseEvent = null) : void
      {
         this.dispatchBtnEvent(UIConfig.TROOP_WINDOW);
      }
      
      private function __closeGuideTipPane(param1:GuideTipPaneEvent = null) : void
      {
         if(Boolean(this.guideTipPane) && contains(this.guideTipPane))
         {
            removeChild(this.guideTipPane);
         }
         this.guideTipPane = null;
      }
      
      public function updateCharSkill(param1:int) : void
      {
         this.shortcutColumnPane.updateCharSkill(param1);
      }
      
      public function showMsg() : void
      {
         if(this._timer)
         {
            this._timer.reset();
            this._timer.start();
         }
         else
         {
            this._timer = new Timer(50);
            this._timer.start();
            this._timer.addEventListener(TimerEvent.TIMER,this.onTimerHand);
         }
      }
      
      public function __showItemFrame(param1:MouseEvent = null) : void
      {
         this.closeGuideTipPane(BeginUIEffectType.FIRST_PICKUP);
         this.dispatchBtnEvent(UIConfig.ITEM_FRAME);
      }
      
      public function __showCashShopWindow(param1:MouseEvent = null) : void
      {
         this.dispatchBtnEvent(UIConfig.CASH_SHOP_WINDOW);
      }
      
      public function updateShortcutKeyDataCount(param1:int, param2:int, param3:int) : void
      {
         this.shortcutColumnPane.updateDataCount(param1,param2,param3);
      }
      
      public function __showSkillFrame(param1:MouseEvent = null) : void
      {
         this.dispatchBtnEvent(UIConfig.SKILL_FRAME);
      }
      
      public function showShortcutColumnPaneGuide(param1:int) : void
      {
         this.shortcutColumnPane.showGuide(param1);
      }
      
      public function __showQuestWindow(param1:MouseEvent = null) : void
      {
         if(Boolean(this.guideTipPane) && this.guideTipPane.type == BeginUIEffectType.TASK_DETAIL)
         {
            API.ui.content.questWindow.showGuide(BeginUIEffectType.SEARCH_NPC);
         }
         this.closeGuideTipPane(BeginUIEffectType.TASK_DETAIL);
         API.ui.content.questTrackerWindow.closeGuideTipPane();
         this.dispatchBtnEvent(UIConfig.QUEST_WINDOW);
      }
      
      public function updateAllCharSkill() : void
      {
         this.shortcutColumnPane.updateAllCharSkill();
      }
      
      public function hideMsg() : void
      {
         this._timer.stop();
         this.friendBtn.filters = [];
      }
      
      public function __showKeyboardFrame(param1:MouseEvent = null) : void
      {
         this.dispatchBtnEvent(UIConfig.SYSTEM_CONFIG_WINDOW);
      }
      
      public function getItemBtnPoint() : Point
      {
         var _loc1_:Point = new Point(0,0);
         return this.itemBtn.localToGlobal(_loc1_);
      }
      
      public function __showFamilyWindow(param1:MouseEvent = null) : void
      {
         this.dispatchBtnEvent(UIConfig.FAMILY_WINDOW);
      }
      
      public function setDefaultSkill(param1:int, param2:int) : void
      {
         this.shortcutColumnPane.setDefaultSkill(param2,param1);
      }
      
      public function removeSkillData(param1:int) : void
      {
         this.shortcutColumnPane.removeCharSkill(param1);
      }
      
      public function setBreath(param1:int) : void
      {
         this.breathPane.setData(param1);
         this.breathPane1.setData(param1);
         if(param1 >= UIConfig.ZQ_MAX)
         {
            if(this.canShowRightTip)
            {
               API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_ZQ_FULL);
               this.canShowRightTip = false;
            }
         }
         else
         {
            this.canShowRightTip = true;
         }
      }
      
      public function setEXP(param1:Number, param2:Number) : void
      {
         this.expBar.setData(param1,param2);
         if(this.expToolTip)
         {
            this.expToolTip.text = CN.replaceString(CN.MENU_EXP_TIP,param1,param2);
         }
         else
         {
            this.expToolTip = MToolTipText.createToolTip(stage,this.expBar,CN.replaceString(CN.MENU_EXP_TIP,param1,param2));
         }
      }
      
      public function setCoolDownEffect(param1:int, param2:int, param3:int, param4:int) : void
      {
         this.shortcutColumnPane.setCoolDownEffect(param1,param2,param3,param4);
      }
      
      public function showGuide(param1:int) : void
      {
         this.__closeGuideTipPane();
         this.guideTipPane = new GuideTipPane();
         this.guideTipPane.setDefaultTipData(param1,GuideTipPane.ARROW_DIRECTION_DOWN);
         if(param1 == BeginUIEffectType.FIRST_PICKUP)
         {
            this.guideTipPane.x = this.itemBtn.x - this.guideTipPane.width + this.itemBtn.width;
         }
         else if(param1 == BeginUIEffectType.TASK_DETAIL)
         {
            this.guideTipPane.x = this.questBtn.x - this.guideTipPane.width + this.itemBtn.width;
         }
         this.guideTipPane.y = this.itemBtn.y - this.guideTipPane.height;
         this.guideTipPane.addEventListener(GuideTipPaneEvent.CLOSE,this.__closeGuideTipPane);
         addChild(this.guideTipPane);
      }
   }
}

