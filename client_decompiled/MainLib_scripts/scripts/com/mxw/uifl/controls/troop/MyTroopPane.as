package com.mxw.uifl.controls.troop
{
   import com.mxw.common.API;
   import com.mxw.common.data.CharacterConfig;
   import com.mxw.common.gameCommon.config.SysCfg;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MCheckBox;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.events.TroopWindowEvent;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.utils.Dictionary;
   
   public class MyTroopPane extends Sprite
   {
      
      private var _data:Object;
      
      public var quitBtn:MButton3;
      
      public var memberCell1:MyTroopPaneCell;
      
      public var memberCell2:MyTroopPaneCell;
      
      private var selectedMemberCell:MyTroopPaneCell;
      
      public var memberCell4:MyTroopPaneCell;
      
      public var tipLabel:MLabel;
      
      public var memberCell3:MyTroopPaneCell;
      
      public var memberCell5:MyTroopPaneCell;
      
      public var memberCell6:MyTroopPaneCell;
      
      private var _nowInCopy:Boolean = false;
      
      public var manifestoLabel:MLabel;
      
      private var _dataDic:Dictionary;
      
      public var createBtn:MButton3;
      
      public var changeLeaderBtn:MButton3;
      
      public var kickBtn:MButton3;
      
      public var saveManifestoBtn:MButton3;
      
      private var _background:DisplayObject;
      
      private var memberCells:Array;
      
      public var showCharInfoBtn:MButton3;
      
      public var manifestoText:MTextInput2;
      
      public var checkBox1:MCheckBox;
      
      public var checkBox2:MCheckBox;
      
      public var checkBox3:MCheckBox;
      
      public var addBtn:MButton3;
      
      public function MyTroopPane()
      {
         super();
         this.createChildren();
         this.init();
      }
      
      public function refreshCopyState(param1:Boolean) : void
      {
         this._nowInCopy = param1;
         this.setBtnsEnabled();
      }
      
      private function isPartyLeader() : Boolean
      {
         return API.dataCenter.isPartyLeader(API.dataCenter.stats.id);
      }
      
      public function sureToAddMember() : void
      {
         API.ui.content.setDOShow(UIConfig.SELECT_PLAYER_2,true);
         if(API.ui.content.selectPlayerWindowInTroopWindow)
         {
            API.ui.content.selectPlayerWindowInTroopWindow.searchType = 2;
            API.ui.content.selectPlayerWindowInTroopWindow.setMultifunctionalBtnText(CN.TROOP_INVITE_JOIN);
            API.ui.content.selectPlayerWindowInTroopWindow.bactHandler(this.__inviteJoinTroop);
         }
      }
      
      public function sureToCreate() : void
      {
         var _loc1_:TroopWindowEvent = new TroopWindowEvent(TroopWindowEvent.CREATE_TROOP);
         EventManager.dispatchEvent(_loc1_);
      }
      
      private function init() : void
      {
         this.tipLabel.text = CN.TROOP_TIP_MORE_MEMBER_MORE_EXP;
         this.checkBox1.selected = CharacterConfig.getInstance().troopAutoAcceptInvite;
         this.checkBox2.selected = CharacterConfig.getInstance().troopAutoAcceptApply;
         this.checkBox3.selected = !SysCfg.getInstance().hideTroopInfoPane;
         this.checkBox1.text = CN.TROOP_OPTION1;
         this.checkBox2.text = CN.TROOP_OPTION2;
         this.checkBox3.text = CN.TROOP_OPTION3;
         this.manifestoLabel.text = CN.TROOP_MANIFESTO;
         this.manifestoText.text = "";
         this.saveManifestoBtn.isDelay = true;
         this.saveManifestoBtn.text = CN.TROOP_SAVE_MANIFESTO_BTN;
         this.createBtn.text = CN.TROOP_CREATE_BUTTON;
         this.quitBtn.text = CN.TROOP_QUIT_BUTTON;
         this.addBtn.text = CN.TROOP_ADD_BTN;
         this.changeLeaderBtn.text = CN.TROOP_CHANGE_LEADER_BTN;
         this.kickBtn.text = CN.TROOP_KICK_BTN;
         this.showCharInfoBtn.text = CN.TROOP_SHOW_CHAR_INFO_BTN;
         this.removeData();
         this.checkBox1.addEventListener(MouseEvent.CLICK,this.__autoAcceptInvite,false,0,true);
         this.checkBox2.addEventListener(MouseEvent.CLICK,this.__autoAcceptApply,false,0,true);
         this.checkBox3.addEventListener(MouseEvent.CLICK,this.__setTroopHPPaneVisible,false,0,true);
         this.saveManifestoBtn.addEventListener(MouseEvent.CLICK,this.__saveManifesto,false,0,true);
         this.createBtn.addEventListener(MouseEvent.CLICK,this.__create,false,0,true);
         this.quitBtn.addEventListener(MouseEvent.CLICK,this.__quit,false,0,true);
         this.addBtn.addEventListener(MouseEvent.CLICK,this.__addMember,false,0,true);
         this.changeLeaderBtn.addEventListener(MouseEvent.CLICK,this.__changeLeader,false,0,true);
         this.kickBtn.addEventListener(MouseEvent.CLICK,this.__kick,false,0,true);
         this.showCharInfoBtn.addEventListener(MouseEvent.CLICK,this.__showCharInfo,false,0,true);
         this.memberCells = [this.memberCell1,this.memberCell2,this.memberCell3,this.memberCell4,this.memberCell5,this.memberCell6];
         this.selectedMemberCell = new MyTroopPaneCell();
         this._dataDic = new Dictionary();
      }
      
      public function addSingleData(param1:Object) : void
      {
         if(this._data)
         {
            if(this._data.members.length < UIConfig.TROOP_MAX_NUM)
            {
               this._data.members.push(param1);
               this.setCellValue(this._data.members.length - 1,param1);
            }
            else
            {
               API.ui.addNotice(CN.TROOP_MEMBER_COUNT_IS_MAX);
            }
         }
         else
         {
            this._data = {
               "members":[param1],
               "manifesto":param1.name + CN.MY_TROOP_PANE_DUIWU
            };
            this.setData(this._data);
         }
      }
      
      private function createChildren() : void
      {
         this._background = new MPane_background();
         this._background.width = 489;
         this._background.height = 326;
         addChild(this._background);
         this.tipLabel = new MGlowLabel();
         this.tipLabel.adjustContent = false;
         this.tipLabel.width = 479;
         this.tipLabel.setPosition(5,3);
         this.tipLabel.color = UIConfig.UI_BLUE;
         addChild(this.tipLabel);
         this.memberCell1 = this.createCell(3,24);
         this.memberCell2 = this.createCell(245,24);
         this.memberCell3 = this.createCell(3,89);
         this.memberCell4 = this.createCell(245,89);
         this.memberCell5 = this.createCell(3,154);
         this.memberCell6 = this.createCell(245,154);
         this.checkBox1 = new MCheckBoxF();
         this.checkBox1.isScale9Grid = false;
         this.checkBox1.width = 470;
         this.checkBox1.y = 221;
         addChild(this.checkBox1);
         this.checkBox2 = new MCheckBoxF();
         this.checkBox2.isScale9Grid = false;
         this.checkBox2.width = 470;
         this.checkBox2.y = 245;
         addChild(this.checkBox2);
         this.checkBox3 = new MCheckBoxF();
         this.checkBox3.isScale9Grid = false;
         this.checkBox3.width = 470;
         this.checkBox3.y = 269;
         addChild(this.checkBox3);
         this.checkBox1.x = this.checkBox2.x = this.checkBox3.x = 8;
         this.manifestoLabel = new MGlowLabel();
         this.manifestoLabel.adjustContent = false;
         this.manifestoLabel.width = 65;
         this.manifestoLabel.color = UIConfig.UI_ORANGE;
         this.manifestoLabel.setPosition(8,298);
         addChild(this.manifestoLabel);
         this.manifestoText = new MTextInput2();
         this.manifestoText.align = "left";
         this.manifestoText.width = 353;
         this.manifestoText.textField.maxChars = 9;
         this.manifestoText.setPosition(68,297);
         addChild(this.manifestoText);
         this.saveManifestoBtn = this.createButton(422,297);
         this.createBtn = this.createButton(208,333);
         this.quitBtn = this.createButton(34,333);
         this.addBtn = this.createButton(121,333);
         this.changeLeaderBtn = this.createButton(208,333);
         this.kickBtn = this.createButton(295,333);
         this.showCharInfoBtn = this.createButton(382,333);
      }
      
      private function __kick(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().isJingJiApply)
         {
            KuaFuManager.getInstance().sureToCancelJingJiApply(this.sureToKick);
         }
         else
         {
            this.sureToKick();
         }
      }
      
      private function __showCharInfo(param1:MouseEvent) : void
      {
         if(Boolean(this.selectedMemberCell) && Boolean(this.selectedMemberCell.data))
         {
            API.ui.clickCharacter(this.selectedMemberCell.data.id);
         }
      }
      
      private function __quit(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().isJingJiApply)
         {
            KuaFuManager.getInstance().sureToCancelJingJiApply(this.sureToQuit);
         }
         else
         {
            this.sureToQuit();
         }
      }
      
      private function __autoAcceptApply(param1:MouseEvent) : void
      {
         CharacterConfig.getInstance().troopAutoAcceptApply = this.checkBox2.selected;
         CharacterConfig.getInstance().synch();
      }
      
      private function __setSelectedCell(param1:MouseEvent) : void
      {
         if(this.selectedMemberCell)
         {
            this.selectedMemberCell.selectedBg.visible = false;
            this.selectedMemberCell = null;
         }
         this.selectedMemberCell = param1.currentTarget as MyTroopPaneCell;
         this.selectedMemberCell.selectedBg.visible = true;
         this.setBtnsEnabled();
      }
      
      private function __addMember(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().isJingJiApply)
         {
            KuaFuManager.getInstance().sureToCancelJingJiApply(this.sureToAddMember);
         }
         else
         {
            this.sureToAddMember();
         }
      }
      
      public function setData(param1:Object) : void
      {
         this.removeData();
         this._data = param1;
         param1.members.sortOn("isOnline",Array.DESCENDING);
         param1.members.sortOn("isCaptain",Array.DESCENDING);
         var _loc2_:int = int(param1.members.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            this.setCellValue(_loc3_,param1.members[_loc3_]);
            _loc3_++;
         }
         this.updateManifesto(param1.manifesto);
      }
      
      public function changeTroopCaptain(param1:int) : void
      {
         var _loc2_:MyTroopPaneCell = this.getCaptainCell();
         _loc2_.setCaptain(false);
         var _loc3_:Object = Util.deepCloneObject(_loc2_.data);
         var _loc4_:MyTroopPaneCell = this._dataDic[param1];
         if(_loc4_)
         {
            _loc4_.setCaptain(true);
            _loc2_.setData(_loc4_.data);
            _loc4_.setData(_loc3_);
            this._dataDic[_loc3_.id] = _loc4_;
            this._dataDic[param1] = _loc2_;
         }
      }
      
      private function __saveManifesto(param1:MouseEvent) : void
      {
         var _loc2_:TroopWindowEvent = null;
         if(this.manifestoText.text.length > 0 && this.manifestoText.text.length <= 9)
         {
            _loc2_ = new TroopWindowEvent(TroopWindowEvent.SAVE_MANIFESTO);
            _loc2_.manifestoContent = this.manifestoText.text;
            EventManager.dispatchEvent(_loc2_);
         }
         else
         {
            API.ui.addNotice(CN.TROOP_INPUT_MANIFESTO);
         }
      }
      
      private function createButton(param1:Number, param2:Number) : MButton3
      {
         var _loc3_:MButton3 = new MButtonF();
         _loc3_.width = UIConfig.btn_width_four;
         _loc3_.x = param1;
         _loc3_.y = param2;
         addChild(_loc3_);
         return _loc3_;
      }
      
      private function __changeLeader(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().isJingJiApply)
         {
            KuaFuManager.getInstance().sureToCancelJingJiApply(this.sureToChangeLeader);
         }
         else
         {
            this.sureToChangeLeader();
         }
      }
      
      private function __setTroopHPPaneVisible(param1:MouseEvent) : void
      {
         SysCfg.getInstance().hideTroopInfoPane = !this.checkBox3.selected;
      }
      
      public function removeData() : void
      {
         var _loc1_:MyTroopPaneCell = null;
         var _loc2_:* = undefined;
         if(this.selectedMemberCell)
         {
            this.selectedMemberCell.selectedBg.visible = false;
         }
         this.selectedMemberCell = null;
         this.manifestoText.text = "";
         for each(_loc1_ in this.memberCells)
         {
            _loc1_.removeData();
            _loc1_.removeEventListener(MouseEvent.CLICK,this.__setSelectedCell);
         }
         this._data = null;
         for(_loc2_ in this._dataDic)
         {
            delete this._dataDic[_loc2_];
         }
         this.setBtnsEnabled();
      }
      
      public function sureToKick() : void
      {
         var _loc1_:TroopWindowEvent = new TroopWindowEvent(TroopWindowEvent.KICK);
         _loc1_.charId = this.selectedMemberCell.data.id;
         EventManager.dispatchEvent(_loc1_);
      }
      
      public function updateTroopMemLevel(param1:int, param2:int) : void
      {
         var _loc3_:MyTroopPaneCell = this._dataDic[param1];
         if(_loc3_)
         {
            _loc3_.updateLevel(param2);
         }
      }
      
      public function updateTroopMemMap(param1:int, param2:int) : void
      {
         var _loc3_:MyTroopPaneCell = this._dataDic[param1];
         if(_loc3_)
         {
            _loc3_.updateMap(param2);
         }
      }
      
      public function sureToQuit() : void
      {
         var _loc1_:TroopWindowEvent = new TroopWindowEvent(TroopWindowEvent.QUIT);
         EventManager.dispatchEvent(_loc1_);
      }
      
      private function __create(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().isJingJiApply)
         {
            KuaFuManager.getInstance().sureToCancelJingJiApply(this.sureToCreate);
         }
         else
         {
            this.sureToCreate();
         }
      }
      
      private function __inviteJoinTroop(param1:Object) : void
      {
         var _loc2_:TroopWindowEvent = null;
         if(param1)
         {
            _loc2_ = new TroopWindowEvent(TroopWindowEvent.INVITE);
            _loc2_.charName = param1.charName;
            EventManager.dispatchEvent(_loc2_);
         }
      }
      
      private function __autoAcceptInvite(param1:MouseEvent) : void
      {
         CharacterConfig.getInstance().troopAutoAcceptInvite = this.checkBox1.selected;
         CharacterConfig.getInstance().synch();
      }
      
      public function sureToChangeLeader() : void
      {
         MDialog.showMessageDialog(CN.replaceString(CN.TROOP_CHANGE_CAPTAIN_TIP,this.selectedMemberCell.data.name),PopUpMananger.stage,this.confirmChangeCaptain,true,MDialog.OK | MDialog.CANCEL);
      }
      
      private function confirmChangeCaptain(param1:int) : void
      {
         var _loc2_:TroopWindowEvent = null;
         if(param1 == MDialog.OK)
         {
            _loc2_ = new TroopWindowEvent(TroopWindowEvent.CHANGE_CAPTAIN);
            _loc2_.charId = this.selectedMemberCell.data.id;
            EventManager.dispatchEvent(_loc2_);
         }
      }
      
      private function setBtnsEnabled() : void
      {
         if(this._nowInCopy)
         {
            this.manifestoText.enableInput = false;
            this.saveManifestoBtn.enabled = this.addBtn.enabled = this.changeLeaderBtn.enabled = this.kickBtn.enabled = this.showCharInfoBtn.enabled = false;
            if(this._data)
            {
               this.createBtn.visible = false;
               this.quitBtn.visible = this.addBtn.visible = this.changeLeaderBtn.visible = this.kickBtn.visible = this.showCharInfoBtn.visible = true;
               this.quitBtn.enabled = true;
            }
            else
            {
               this.createBtn.enabled = false;
               this.createBtn.visible = true;
               this.quitBtn.enabled = false;
               this.quitBtn.visible = this.addBtn.visible = this.changeLeaderBtn.visible = this.kickBtn.visible = this.showCharInfoBtn.visible = false;
            }
         }
         else if(this._data)
         {
            this.manifestoText.enableInput = this.isPartyLeader() ? true : false;
            this.saveManifestoBtn.enabled = this.isPartyLeader();
            this.createBtn.visible = false;
            this.quitBtn.enabled = true;
            this.addBtn.enabled = this.isPartyLeader() && this._data.members.length < UIConfig.TROOP_MAX_NUM;
            this.changeLeaderBtn.enabled = this.kickBtn.enabled = this.selectedMemberCell && this.selectedMemberCell.data && this.selectedMemberCell.data.id != API.dataCenter.stats.id && this.isPartyLeader();
            this.showCharInfoBtn.enabled = Boolean(this.selectedMemberCell) && Boolean(this.selectedMemberCell.data) && this.selectedMemberCell.data.id != API.dataCenter.stats.id;
            this.quitBtn.visible = this.addBtn.visible = this.changeLeaderBtn.visible = this.kickBtn.visible = this.showCharInfoBtn.visible = true;
         }
         else
         {
            this.manifestoText.enableInput = false;
            this.createBtn.visible = true;
            this.saveManifestoBtn.enabled = this.quitBtn.visible = this.addBtn.visible = this.changeLeaderBtn.visible = this.kickBtn.visible = this.showCharInfoBtn.visible = false;
         }
      }
      
      public function updateManifesto(param1:String) : void
      {
         this.manifestoText.text = param1;
         this.setBtnsEnabled();
      }
      
      private function setCellValue(param1:int, param2:Object) : void
      {
         var _loc3_:MyTroopPaneCell = null;
         if(param1 < 6)
         {
            _loc3_ = this.memberCells[param1];
            if(_loc3_)
            {
               this._dataDic[param2.id] = _loc3_;
               _loc3_.setData(param2);
               _loc3_.addEventListener(MouseEvent.CLICK,this.__setSelectedCell,false,0,true);
            }
         }
      }
      
      private function createCell(param1:Number, param2:Number) : MyTroopPaneCell
      {
         var _loc3_:MyTroopPaneCell = new MyTroopPaneCell();
         _loc3_.x = param1;
         _loc3_.y = param2;
         addChild(_loc3_);
         return _loc3_;
      }
      
      private function getCaptainCell() : MyTroopPaneCell
      {
         var _loc1_:MyTroopPaneCell = null;
         var _loc2_:* = undefined;
         for(_loc2_ in this._dataDic)
         {
            _loc1_ = this._dataDic[_loc2_] as MyTroopPaneCell;
            if(Boolean(_loc1_.data) && Boolean(_loc1_.data.isCaptain))
            {
               return _loc1_;
            }
         }
         return null;
      }
   }
}

