package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.KeyCode;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.common.ui.textParser.StructuredText;
   import com.mxw.data.npc.NPCTalkCmdType;
   import com.mxw.game.world.handlers.WaiGuaHandler;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.husong.HuSongQuestManager;
   import com.mxw.uifl.events.GuideTipPaneEvent;
   import com.mxw.uifl.quest.QuestDataManager;
   import com.mxw.uifl.quest.data.QuestInfoData;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.events.TextEvent;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   
   public class QuestDialog extends Sprite
   {
      
      private static var _dialog:QuestDialog;
      
      private static const MIN_NPC_SAID_HEIGHT:Number = 77;
      
      private static const MIN_PLAYER_SAID_HEIGHT:Number = 74;
      
      private var _huSongQuestTotal:int;
      
      private var guideTipPane:GuideTipPane;
      
      private var _npcSaidSkin:DisplayObject;
      
      private var _data:Object;
      
      private var _text:String;
      
      private var _npcTextArea:StructuredText;
      
      private var _npcId:int;
      
      private var _huSongQuestStats:int;
      
      private var _huSongQuestLoopid:int;
      
      private var _playerSaidSkin:DisplayObject;
      
      private var _npcLabel:MGlowLabel;
      
      public function QuestDialog()
      {
         super();
         this.drawSkin();
         addEventListener(Event.ADDED_TO_STAGE,this.onAddStageHand);
         addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoveStageHand);
      }
      
      public static function closeDialog() : void
      {
         if(_dialog)
         {
            _dialog.closeDialog();
         }
      }
      
      public static function closeDialogOnHuSong() : void
      {
         if(_dialog)
         {
            _dialog.clickPlayerSaidHandler(null);
            _dialog.closeDialog();
         }
      }
      
      public static function showDialog(param1:int, param2:String, param3:Object) : QuestDialog
      {
         closeDialog();
         _dialog = new QuestDialog();
         _dialog.drawView(param1,param2,param3);
         return _dialog;
      }
      
      private function addKeyDownEvent() : void
      {
         if(PopUpMananger.stage)
         {
            PopUpMananger.stage.addEventListener(KeyboardEvent.KEY_DOWN,this.__onKeyDown);
         }
      }
      
      private function onRemoveStageHand(param1:Event) : void
      {
         removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemoveStageHand);
         this.removeKeyDownEvent();
      }
      
      private function selectionLinKHandler(param1:TextEvent) : void
      {
         if(int(param1.text) == -1 && this._huSongQuestStats == QuestInfoData.STATUS_NOT_ACCEPTED)
         {
            HuSongQuestManager.getInstance().showHuSongQuestWindow(this._huSongQuestLoopid,this._huSongQuestTotal);
         }
         else
         {
            API.client.requestNPCMoreTalkEx(NPCTalkCmdType.SELECTION,int(param1.text));
            TextField(param1.target).removeEventListener(TextEvent.LINK,this.selectionLinKHandler);
         }
         this.closeDialog();
      }
      
      private function __closeGuideTipPane(param1:GuideTipPaneEvent = null) : void
      {
         if(Boolean(this.guideTipPane) && contains(this.guideTipPane))
         {
            removeChild(this.guideTipPane);
         }
         this.guideTipPane = null;
      }
      
      private function clickMenuHandler(param1:MouseEvent) : void
      {
         var _loc2_:SelectionLalel = param1.currentTarget as SelectionLalel;
         _loc2_.removeEventListener(MouseEvent.CLICK,this.clickMenuHandler);
         API.client.requestNPCMoreTalkEx(NPCTalkCmdType.MENU,_loc2_.value);
         this.closeDialog();
      }
      
      private function clickPlayerSaidHandler(param1:MouseEvent) : void
      {
         if(param1)
         {
            param1.stopImmediatePropagation();
         }
         API.client.requestNPCMoreTalkEx(NPCTalkCmdType.NEXT,1);
         this.closeDialog();
      }
      
      private function drawSkin() : void
      {
         this._npcSaidSkin = new QuestDialog_npcSaidSkin();
         addChild(this._npcSaidSkin);
         this._playerSaidSkin = new QuestDialog_playerSaidSkin();
         addChild(this._playerSaidSkin);
      }
      
      private function __onKeyDown(param1:KeyboardEvent) : void
      {
         if(param1.keyCode == KeyCode.KEY_ESC)
         {
            this.__clickStageHandler(null);
         }
      }
      
      public function closeDialog() : void
      {
         var _loc1_:DisplayObject = null;
         while(numChildren > 0)
         {
            _loc1_ = removeChildAt(0);
            if(_loc1_ is SelectionLalel)
            {
               SelectionLalel(_loc1_).destroy();
            }
         }
         PopUpMananger.removeWindow(this);
      }
      
      private function onAddStageHand(param1:Event) : void
      {
         removeEventListener(Event.ADDED_TO_STAGE,this.onAddStageHand);
         this.addKeyDownEvent();
      }
      
      private function removeKeyDownEvent() : void
      {
         if(PopUpMananger.stage)
         {
            PopUpMananger.stage.removeEventListener(KeyboardEvent.KEY_DOWN,this.__onKeyDown);
         }
      }
      
      private function createSelection() : void
      {
         var _loc1_:Number = Number(NaN);
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:SelectionLalel = null;
         var _loc5_:Object = null;
         var _loc6_:String = null;
         var _loc7_:Object = null;
         var _loc8_:Number = Number(NaN);
         var _loc9_:Number = Number(NaN);
         var _loc10_:String = null;
         var _loc11_:String = null;
         var _loc12_:int = 0;
         var _loc13_:StructuredText = null;
         var _loc14_:Number = Number(NaN);
         var _loc15_:Number = Number(NaN);
         var _loc16_:Number = Number(NaN);
         var _loc17_:Number = Number(NaN);
         var _loc18_:Rectangle = null;
         _loc1_ = this._playerSaidSkin.y + 20;
         _loc15_ = _loc1_;
         _loc16_ = _loc1_ - this._playerSaidSkin.y;
         _loc17_ = Number(NaN);
         if(this._data.hasOwnProperty("menu"))
         {
            _loc2_ = this._data.menu;
            for each(_loc3_ in _loc2_)
            {
               _loc4_ = new SelectionLalel(_loc3_.text,_loc3_.value);
               _loc4_.x = this._npcTextArea.x;
               _loc4_.y = _loc1_;
               _loc1_ += _loc4_.height;
               _loc15_ = _loc4_.y + _loc4_.height;
               addChild(_loc4_);
               _loc4_.addEventListener(MouseEvent.CLICK,this.clickMenuHandler);
               _loc18_ = _loc4_.getBounds(this);
               if(isNaN(_loc17_) || _loc18_.top < _loc17_)
               {
                  _loc17_ = _loc18_.top;
               }
               if(isNaN(_loc15_) || _loc18_.bottom > _loc15_)
               {
                  _loc15_ = _loc18_.bottom;
               }
            }
            if(!this._data.hasOwnProperty("selection"))
            {
               if(!isNaN(_loc17_) && !isNaN(_loc15_))
               {
                  _loc16_ = _loc17_ - this._playerSaidSkin.y;
                  _loc14_ = _loc15_ - this._playerSaidSkin.y + _loc16_;
                  if(_loc14_ < QuestDialog.MIN_PLAYER_SAID_HEIGHT)
                  {
                     _loc14_ = QuestDialog.MIN_PLAYER_SAID_HEIGHT;
                  }
                  this._playerSaidSkin.height = _loc14_;
               }
               else
               {
                  this._playerSaidSkin.height = QuestDialog.MIN_PLAYER_SAID_HEIGHT;
               }
               return;
            }
         }
         if(this._data.hasOwnProperty("selection"))
         {
            _loc5_ = this._data.selection;
            _loc6_ = "";
            for each(_loc7_ in _loc5_)
            {
               _loc10_ = "";
               _loc11_ = "";
               if(_loc6_ != "")
               {
                  _loc10_ = "<br/>";
               }
               _loc11_ = _loc7_.text;
               switch(QuestDataManager.getInstance().getQuestType(_loc7_.tag.quest))
               {
                  case QuestInfoData.TRUNK_QUEST:
                     _loc11_ = CN.QUEST_DIALOG_ZHUXIAN + _loc11_;
                     break;
                  case QuestInfoData.BRANCH_QUEST:
                     _loc11_ = CN.QUEST_DIALOG_ZHIXIAN + _loc11_;
                     break;
                  case QuestInfoData.DAILY_QUEST:
                     _loc11_ = CN.QUEST_DIALOG_RIHUAN + _loc11_;
                     _loc12_ = int(_loc7_.tag.loopCount);
                     _loc11_ += "(" + _loc7_.tag.loopId + "/" + _loc12_ + ")";
                     WaiGuaHandler.getInstance().popUpTuiJianWidnow();
                     break;
                  case QuestInfoData.WEEKLY_QUEST:
                     _loc11_ = CN.QUEST_DIALOG_ZHOUHUAN + _loc11_;
                     _loc12_ = int(_loc7_.tag.loopCount);
                     _loc11_ += "(" + _loc7_.tag.loopId + "/" + _loc12_ + ")";
                     WaiGuaHandler.getInstance().popUpTuiJianWidnow();
                     break;
                  case QuestInfoData.MONTHLY_QUEST:
                     _loc11_ = CN.QUEST_DIALOG_YUHUAN + _loc11_;
                     break;
                  case QuestInfoData.LOOP_QUEST:
                     _loc11_ = CN.QUEST_DIALOG_GUAJI + _loc11_;
                     _loc12_ = int(_loc7_.tag.loopCount);
                     _loc11_ += "(" + _loc7_.tag.loopId + "/" + _loc12_ + ")";
                     break;
                  case QuestInfoData.HUSONG_QUEST:
                     _loc11_ = LangUtil.get("QUEST_DIALOG_HUSONG") + _loc11_;
                     _loc12_ = int(_loc7_.tag.loopCount);
                     _loc11_ += "(" + _loc7_.tag.loopId + "/" + _loc12_ + ")";
                     this._huSongQuestStats = _loc7_.tag.status;
                     this._huSongQuestLoopid = _loc7_.tag.loopId;
                     this._huSongQuestTotal = _loc7_.tag.loopCount;
                     if(this._huSongQuestStats == 0)
                     {
                        _loc7_.value = -1;
                     }
                     break;
                  case QuestInfoData.BANGHUI_QUEST:
                     _loc11_ = LangUtil.get("QUEST_DIALOG_FAMILLY") + _loc11_;
                     _loc12_ = int(_loc7_.tag.loopCount);
                     _loc11_ += "(" + _loc7_.tag.loopId + "/" + _loc12_ + ")";
               }
               switch(_loc7_.tag.status)
               {
                  case 0:
                     _loc11_ += CN.QUEST_DIALOG_KEJIE;
                     _loc11_ = "<font color=\'#00ff00\'>" + _loc11_ + "</font>";
                     break;
                  case 1:
                     _loc11_ += CN.QUEST_DIALOG_JINXINGZHONG;
                     _loc11_ = "<font color=\'#1e90ff\'>" + _loc11_ + "</font>";
                     break;
                  case 2:
                     _loc11_ += CN.QUEST_DIALOG_KEJIAO;
                     _loc11_ = "<font color=\'#00ff00\'>" + _loc11_ + "</font>";
                     break;
                  case 3:
                     _loc11_ = "<font color=\'#00ff00\'>" + _loc11_ + "</font>";
                     break;
                  case 4:
                     _loc11_ += CN.QUEST_DIALOG_DUIHUA;
                     _loc11_ = "<font color=\'#00ff00\'>" + _loc11_ + "</font>";
               }
               _loc11_ = "<a href=\"event:" + _loc7_.value + "\">" + _loc11_ + "</a>";
               _loc6_ += _loc10_ + "<textformat leading=\'5\'>" + _loc11_ + "</textformat>";
            }
            _loc8_ = 0;
            if(_loc6_)
            {
               _loc13_ = new StructuredText(_loc6_,this._playerSaidSkin.width - 140);
               _loc13_.x = (this._playerSaidSkin.width - _loc13_.textfield.textWidth - 4) / 2;
               _loc13_.filters = BaseUtil.getGlowFilter();
               addChild(_loc13_);
               _loc8_ = _loc13_.height + 40;
            }
            if(_loc13_)
            {
               _loc9_ = _loc1_ - this._playerSaidSkin.y < QuestDialog.MIN_PLAYER_SAID_HEIGHT ? QuestDialog.MIN_PLAYER_SAID_HEIGHT : _loc1_ - this._playerSaidSkin.y;
               _loc9_ = _loc9_ < _loc8_ ? _loc8_ : _loc9_;
               this._playerSaidSkin.height = _loc9_;
               _loc13_.y = this._playerSaidSkin.y + (this._playerSaidSkin.height - _loc13_.height) / 2;
               _loc15_ = Math.max(_loc15_,_loc13_.y + _loc13_.height);
               _loc13_.addEventListener(TextEvent.LINK,this.selectionLinKHandler);
            }
         }
         _loc14_ = _loc15_ - this._playerSaidSkin.y + _loc16_;
         if(isNaN(_loc14_) || _loc14_ < QuestDialog.MIN_PLAYER_SAID_HEIGHT)
         {
            _loc14_ = QuestDialog.MIN_PLAYER_SAID_HEIGHT;
         }
         this._playerSaidSkin.height = _loc14_;
      }
      
      private function __clickStageHandler(param1:MouseEvent) : void
      {
         API.client.requestNPCMoreTalkEx(NPCTalkCmdType.CLOSE,-1);
         this.closeDialog();
      }
      
      private function drawView(param1:int, param2:String, param3:Object) : void
      {
         this._npcId = param1;
         this._text = param2;
         this._data = param3;
         this._npcLabel = new MGlowLabel();
         this._npcLabel.color = UIConfig.UI_YELLOW;
         this._npcLabel.bold = true;
         this._npcLabel.fontSize = 14;
         this._npcLabel.text = StringTool.getNpcString(this._npcId);
         this._npcLabel.x = 10;
         this._npcLabel.y = UIConfig.CONTENT_GAP;
         addChild(this._npcLabel);
         this._npcTextArea = new StructuredText("<font color=\'#ffffff\'>" + param2 + "</font>",this._npcSaidSkin.width - 50);
         this._npcTextArea.width = this._npcSaidSkin.width - 50;
         this._npcTextArea.x = 25;
         this._npcTextArea.y = this._npcLabel.y + this._npcLabel.height + 10;
         this._npcTextArea.filters = BaseUtil.getGlowFilter();
         addChild(this._npcTextArea);
         var _loc4_:Number = this._npcTextArea.y + this._npcTextArea.height + 20;
         this._npcSaidSkin.height = _loc4_ < MIN_NPC_SAID_HEIGHT ? MIN_NPC_SAID_HEIGHT : _loc4_;
         this._playerSaidSkin.y = this._npcSaidSkin.y + this._npcSaidSkin.height + 5;
         if(param3.hasOwnProperty("text"))
         {
            this.createPlayerTextArea();
         }
         else
         {
            this.createSelection();
         }
         PopUpMananger.centerWindow(this);
      }
      
      private function createPlayerTextArea() : void
      {
         var _loc1_:StructuredText = new StructuredText("<font color=\'#00ff00\'>" + this._data.text + "</font>",this._npcSaidSkin.width - 50);
         _loc1_.width = this._npcSaidSkin.width - 50;
         _loc1_.x = this._npcTextArea.x;
         addChild(_loc1_);
         _loc1_.filters = BaseUtil.getGlowFilter();
         var _loc2_:Number = _loc1_.height + 40;
         this._playerSaidSkin.height = _loc2_ < MIN_PLAYER_SAID_HEIGHT ? MIN_PLAYER_SAID_HEIGHT : _loc2_;
         _loc1_.y = this._playerSaidSkin.y + (this._playerSaidSkin.height - _loc1_.height) / 2;
         _loc1_.addEventListener(MouseEvent.CLICK,this.clickPlayerSaidHandler,false,0,true);
         this._playerSaidSkin.addEventListener(MouseEvent.CLICK,this.clickPlayerSaidHandler,false,0,true);
      }
      
      public function showGuide(param1:int) : void
      {
         this.__closeGuideTipPane();
         this.guideTipPane = new GuideTipPane();
         this.guideTipPane.mouseEnabled = false;
         this.guideTipPane.setDefaultTipData(param1,GuideTipPane.ARROW_DIRECTION_TOP);
         this.guideTipPane.x = width - this.guideTipPane.width >> 1;
         this.guideTipPane.y = height + 40;
         this.guideTipPane.addEventListener(GuideTipPaneEvent.CLOSE,this.__closeGuideTipPane);
         addChild(this.guideTipPane);
      }
   }
}

import com.mxw.common.ui.UIConfig;
import com.mxw.uifl.base.controls.MGlowLabel;
import flash.display.DisplayObject;
import flash.display.Sprite;

class SelectionLalel extends Sprite
{
   
   public var value:int;
   
   public function SelectionLalel(param1:String, param2:int)
   {
      super();
      this.value = param2;
      buttonMode = true;
      useHandCursor = true;
      var _loc3_:DisplayObject = new QuestDialog_hand();
      addChild(_loc3_);
      var _loc4_:MGlowLabel = new MGlowLabel();
      _loc4_.color = UIConfig.UI_GREEN;
      _loc4_.text = param1;
      addChild(_loc4_);
      _loc4_.x = _loc3_.width + 5;
      _loc4_.y = -7;
   }
   
   public function destroy() : void
   {
      while(numChildren > 0)
      {
         removeChildAt(0);
      }
   }
}
