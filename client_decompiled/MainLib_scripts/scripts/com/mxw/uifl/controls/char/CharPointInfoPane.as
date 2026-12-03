package com.mxw.uifl.controls.char
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.spousal.WeddingWindowController;
   import com.mxw.uifl.events.ChatEvent;
   import com.mxw.uifl.events.FriendPaneEvent;
   import com.mxw.uifl.events.TradeWindowEvent;
   import com.mxw.uifl.events.TroopWindowEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   
   public class CharPointInfoPane extends Sprite
   {
      
      public var whisperBtn:MButton3;
      
      public var skillBar:MBar;
      
      private var luckTf:MLabel;
      
      private var dexterityLabel:MLabel;
      
      private var intelligenceTf:MLabel;
      
      private var pointCell:MTextInput2;
      
      private var strengthTf:MLabel;
      
      private var pointTf:MLabel;
      
      public var troopBtn:MButton3;
      
      public var biShiBtn:MButton3;
      
      private var strengthLabel:MLabel;
      
      private var luckCell:MTextInput2;
      
      public var addFriendBtn:MButton3;
      
      public var praiseBtn:MButton3;
      
      private var intelligenceCell:MTextInput2;
      
      private var luckLabel:MLabel;
      
      private var pointLabel:MLabel;
      
      private var dexterityCell:MTextInput2;
      
      private var strengthCell:MTextInput2;
      
      private var infoBtn:MButton3;
      
      public var jingMaiBar:MBar;
      
      public var tradeBtn:MButton3;
      
      private var dexterityTf:MLabel;
      
      public var achievementBar:MBar;
      
      private var _value:Object;
      
      private var intelligenceLabel:MLabel;
      
      public function CharPointInfoPane()
      {
         super();
         this.skillBar.labelText = CN.SKILL_STATE;
         this.jingMaiBar.labelText = CN.BA_MEN_JINDU;
         this.achievementBar.labelText = CN.CHENG_JIU_JINDU;
         this.setBarStyle(this.skillBar);
         this.setBarStyle(this.jingMaiBar);
         this.setBarStyle(this.achievementBar);
         this.whisperBtn.text = CN.CHARACTOR_BTN_WHISPER;
         this.tradeBtn.text = CN.CHARACTOR_BTN_TRADE;
         this.addFriendBtn.text = CN.CHARACTOR_BTN_ADDFRIEND;
         this.troopBtn.text = CN.CHARACTOR_BTN_TROOP;
         this.whisperBtn.width = this.tradeBtn.width = this.addFriendBtn.width = this.troopBtn.width = 58;
         this.praiseBtn.text = CN.CHARACTOR_BTN_PRAISE;
         this.biShiBtn.text = CN.CHARACTOR_BTN_BI_SHI;
         this.praiseBtn.visible = this.biShiBtn.visible = false;
         this.whisperBtn.y += 9;
         this.tradeBtn.y += 9;
         this.addFriendBtn.y += 15;
         this.troopBtn.y += 15;
         this.whisperBtn.textFilters = this.tradeBtn.textFilters = this.addFriendBtn.textFilters = this.troopBtn.textFilters = this.praiseBtn.textFilters = this.biShiBtn.textFilters = BaseUtil.getGlowFilter(6824704);
         this.whisperBtn.addEventListener(MouseEvent.CLICK,this.__whisper,false,0,true);
         this.tradeBtn.addEventListener(MouseEvent.CLICK,this.__trade,false,0,true);
         this.addFriendBtn.addEventListener(MouseEvent.CLICK,this.__addFriend,false,0,true);
         this.troopBtn.addEventListener(MouseEvent.CLICK,this.__troop,false,0,true);
         this.praiseBtn.addEventListener(MouseEvent.CLICK,this.__praise,false,0,true);
         this.biShiBtn.addEventListener(MouseEvent.CLICK,this.__biShi,false,0,true);
      }
      
      private function __trade(param1:MouseEvent) : void
      {
         this.tradeBtn.enabled = false;
         var _loc2_:TradeWindowEvent = new TradeWindowEvent(TradeWindowEvent.TRADE_INVITE);
         _loc2_.charId = this._value.id;
         dispatchEvent(_loc2_);
      }
      
      private function __biShi(param1:MouseEvent) : void
      {
      }
      
      private function onClickInfoBtn(param1:MouseEvent) : void
      {
         API.ui.clickCharacter(WeddingWindowController.getInstance().Data.charId);
      }
      
      private function newCharAddPointPane() : void
      {
         this.strengthLabel = BaseUtil.getLabel(CN.CHAR_FIRST_ATTR_ATTACK,UIConfig.UI_ORANGE,true);
         this.strengthLabel.width = 39;
         this.setTextFieldText(this.strengthLabel);
         this.dexterityLabel = BaseUtil.getLabel(CN.CHAR_FIRST_ATTR_DEFENCE,UIConfig.UI_ORANGE,true);
         this.dexterityLabel.width = this.strengthLabel.width;
         this.setTextFieldText(this.dexterityLabel);
         this.intelligenceLabel = BaseUtil.getLabel(CN.CHAR_FIRST_ATTR_DEXTERITY,UIConfig.UI_ORANGE,true);
         this.intelligenceLabel.width = this.strengthLabel.width;
         this.setTextFieldText(this.intelligenceLabel);
         this.luckLabel = BaseUtil.getLabel(CN.CHAR_FIRST_ATTR_STRENGTH,UIConfig.UI_ORANGE,true);
         this.luckLabel.width = this.strengthLabel.width;
         this.setTextFieldText(this.luckLabel);
         this.pointLabel = BaseUtil.getLabel(CN.CHARACTOR_POTENTIAL,UIConfig.UI_ORANGE,true);
         this.pointLabel.width = this.strengthLabel.width;
         this.setTextFieldText(this.pointLabel);
         this.strengthCell = new MTextInput2();
         this.setTextFieldBg(this.strengthCell);
         this.dexterityCell = new MTextInput2();
         this.setTextFieldBg(this.dexterityCell);
         this.intelligenceCell = new MTextInput2();
         this.setTextFieldBg(this.intelligenceCell);
         this.luckCell = new MTextInput2();
         this.setTextFieldBg(this.luckCell);
         this.pointCell = new MTextInput2();
         this.setTextFieldBg(this.pointCell);
         this.strengthTf = BaseUtil.getLabel("",UIConfig.UI_ORANGE,true);
         this.strengthTf.width = 40;
         this.strengthTf.align = TextFieldAutoSize.CENTER;
         this.setTextFieldText(this.strengthTf);
         this.dexterityTf = BaseUtil.getLabel("",UIConfig.UI_ORANGE,true);
         this.dexterityTf.width = this.strengthTf.width;
         this.dexterityTf.align = TextFieldAutoSize.CENTER;
         this.setTextFieldText(this.dexterityTf);
         this.intelligenceTf = BaseUtil.getLabel("",UIConfig.UI_ORANGE,true);
         this.intelligenceTf.width = this.strengthTf.width;
         this.intelligenceTf.align = TextFieldAutoSize.CENTER;
         this.setTextFieldText(this.intelligenceTf);
         this.luckTf = BaseUtil.getLabel("",UIConfig.UI_ORANGE,true);
         this.luckTf.width = this.strengthTf.width;
         this.luckTf.align = TextFieldAutoSize.CENTER;
         this.setTextFieldText(this.luckTf);
         this.pointTf = BaseUtil.getLabel("0",UIConfig.UI_ORANGE,true);
         this.pointTf.width = this.strengthTf.width;
         this.pointTf.align = TextFieldAutoSize.CENTER;
         this.setTextFieldText(this.pointTf);
         this.infoBtn = new MButtonF();
         this.infoBtn.isScale9Grid = false;
         this.infoBtn.width = UIConfig.btn_width_six;
         this.infoBtn.text = LangUtil.get("CHARPOININFOPANE_INFOBTNTEXT");
         this.infoBtn.addEventListener(MouseEvent.CLICK,this.onClickInfoBtn,false,0,true);
         addChild(this.infoBtn);
      }
      
      private function __whisper(param1:MouseEvent) : void
      {
         var _loc2_:ChatEvent = new ChatEvent(ChatEvent.CHECK_ONLINE);
         _loc2_.playName = this._value.name;
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function setTextFieldBg(param1:MTextInput2) : void
      {
         param1.width = 41;
         param1.align = "center";
         addChild(param1);
      }
      
      private function __addFriend(param1:MouseEvent) : void
      {
         var _loc2_:FriendPaneEvent = null;
         if(API.dataCenter.friendListData.isFriend(this._value.id))
         {
            API.ui.addNotice(CN.FRIEND_TIP_CHAR_IS_FRIEND_ALREADY);
         }
         else
         {
            _loc2_ = new FriendPaneEvent(FriendPaneEvent.ADD_FRIEND);
            _loc2_.groupName = "";
            _loc2_.friendName = this._value.name;
            _loc2_.friendId = this._value.id;
            EventManager.dispatchEvent(_loc2_);
         }
      }
      
      private function hideBtn() : void
      {
         this.whisperBtn.visible = this.tradeBtn.visible = this.addFriendBtn.visible = this.troopBtn.visible = this.praiseBtn.visible = this.biShiBtn.visible = false;
      }
      
      public function updateUi() : void
      {
         this.hideBtn();
         this.newCharAddPointPane();
         this.dolayout();
      }
      
      public function setApInfoData(param1:Object) : void
      {
         this.strengthTf.text = param1.apAtk;
         this.dexterityTf.text = param1.apDef;
         this.intelligenceTf.text = param1.apDex;
         this.luckTf.text = param1.apPhy;
         this.pointTf.text = param1.apRemain;
      }
      
      public function setData(param1:Object) : void
      {
         this._value = param1;
         this.skillBar.setData(param1.skillLevel,UIConfig.SKILL_MAX_POINTS);
         this.jingMaiBar.setData(param1.jingmaiLevel,param1.jinmaiTotalLevel);
         this.achievementBar.setData(param1.chengjiuPoints,UIConfig.CHENG_JIU_MAX_POINTS);
         this.tradeBtn.enabled = true;
         this.troopBtn.enabled = !API.dataCenter.isInTroop(param1.id);
      }
      
      private function __praise(param1:MouseEvent) : void
      {
      }
      
      private function setTextFieldText(param1:MLabel) : void
      {
         param1.adjustContent = false;
         param1.height = 18;
         addChild(param1);
      }
      
      private function setBarStyle(param1:MBar) : void
      {
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.bold = false;
         _loc2_.color = UIConfig.UI_ORANGE;
         param1.mLabel.textFormat = _loc2_;
         param1.setLabelWidth(58);
      }
      
      private function __troop(param1:MouseEvent) : void
      {
         var _loc2_:TroopWindowEvent = new TroopWindowEvent(TroopWindowEvent.INVITE);
         _loc2_.charName = this._value.name;
         dispatchEvent(_loc2_);
      }
      
      private function dolayout() : void
      {
         this.strengthLabel.x = this.achievementBar.x;
         this.strengthLabel.y = this.achievementBar.y + this.achievementBar.height + 12;
         this.strengthCell.x = this.strengthLabel.x + this.strengthLabel.width + 2;
         this.strengthCell.y = this.strengthLabel.y;
         this.strengthTf.x = this.strengthCell.x;
         this.strengthTf.y = this.strengthCell.y;
         this.dexterityLabel.x = this.strengthCell.x + this.strengthCell.width + 2;
         this.dexterityLabel.y = this.strengthLabel.y;
         this.dexterityCell.x = this.dexterityLabel.x + this.dexterityLabel.width + 2;
         this.dexterityCell.y = this.strengthCell.y;
         this.dexterityTf.x = this.dexterityCell.x;
         this.dexterityTf.y = this.dexterityCell.y;
         this.intelligenceLabel.x = this.strengthLabel.x;
         this.intelligenceLabel.y = this.strengthLabel.y + this.strengthLabel.height + 4;
         this.intelligenceCell.x = this.intelligenceLabel.x + this.intelligenceLabel.width + 2;
         this.intelligenceCell.y = this.intelligenceLabel.y;
         this.intelligenceTf.x = this.intelligenceCell.x;
         this.intelligenceTf.y = this.intelligenceCell.y;
         this.luckLabel.x = this.intelligenceCell.x + this.intelligenceCell.width + 2;
         this.luckLabel.y = this.intelligenceLabel.y;
         this.luckCell.x = this.luckLabel.x + this.luckLabel.width + 2;
         this.luckCell.y = this.intelligenceCell.y;
         this.luckTf.x = this.luckCell.x;
         this.luckTf.y = this.luckCell.y;
         this.pointLabel.x = this.strengthLabel.x;
         this.pointLabel.y = this.intelligenceLabel.y + this.intelligenceLabel.height + 4;
         this.pointCell.x = this.pointLabel.x + this.pointLabel.width + 2;
         this.pointCell.y = this.pointLabel.y;
         this.pointTf.x = this.pointCell.x;
         this.pointTf.y = this.pointCell.y;
         this.infoBtn.x = this.pointCell.x + this.pointCell.width;
         this.infoBtn.y = this.pointCell.y;
      }
   }
}

