package com.mxw.uifl.controls.itemRenderer
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.common.ui.textParser.StructuredText;
   import com.mxw.common.ui.textParser.TextLinkEvent;
   import com.mxw.game.world.handlers.WaiGuaHandler;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.famillyquest.FamillyQuestManager;
   import com.mxw.uifl.quest.QuestDataManager;
   import com.mxw.uifl.quest.data.QuestInfoData;
   import flash.display.Sprite;
   import flash.events.Event;
   
   public class QuestTrackerItemRenderer extends Sprite
   {
      
      private static const NPC:String = "findNpc";
      
      private static const MOB:String = "mob";
      
      private var _quest:QuestInfoData;
      
      private var _findNpc:int;
      
      private var _requireField:StructuredText;
      
      private var _label:MLabel;
      
      public var itemHeight:Number = 0;
      
      public var parrentTab:int;
      
      public function QuestTrackerItemRenderer()
      {
         super();
      }
      
      public function destroy() : void
      {
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      public function set quest(param1:Object) : void
      {
         if(param1)
         {
            this._quest = param1 as QuestInfoData;
            if(this._quest.isLoaded)
            {
               this.drawItem(null);
            }
            else
            {
               this._quest.addEventListener(QuestInfoData.DATA_COMPELETE,this.drawItem);
            }
         }
      }
      
      private function drawItem(param1:Event) : void
      {
         if(param1)
         {
            this._quest.removeEventListener(QuestInfoData.DATA_COMPELETE,this.drawItem);
         }
         this._label = new MGlowLabel();
         this._label.color = UIConfig.UI_BLUE;
         addChild(this._label);
         this._label.adjustContent = false;
         this._label.width = 160;
         this._label.buttonMode = true;
         var _loc2_:String = this._quest.name;
         switch(this._quest.questType)
         {
            case QuestInfoData.TRUNK_QUEST:
               _loc2_ = CN.QUEST_TRACKER_ITME_RENDERER_ZHUXIAN + _loc2_;
               break;
            case QuestInfoData.BRANCH_QUEST:
               _loc2_ = CN.QUEST_TRACKER_ITME_RENDERER_ZHIXIAN + _loc2_;
               break;
            case QuestInfoData.DAILY_QUEST:
               _loc2_ = CN.QUEST_TRACKER_ITME_RENDERER_RIHUAN + _loc2_;
               break;
            case QuestInfoData.WEEKLY_QUEST:
               _loc2_ = CN.QUEST_TRACKER_ITME_RENDERER_ZHOUHUAN + _loc2_;
               break;
            case QuestInfoData.MONTHLY_QUEST:
               _loc2_ = CN.QUEST_TRACKER_ITME_RENDERER_YUEHUAN + _loc2_;
               break;
            case QuestInfoData.LOOP_QUEST:
               _loc2_ = CN.QUEST_TRACKER_ITME_RENDERER_GUAJI + _loc2_;
               break;
            case QuestInfoData.HUODONG_QUEST:
               _loc2_ = LangUtil.get("QUEST_TRACKER_ITME_RENDERER_HUODONG") + _loc2_;
               break;
            case QuestInfoData.HUSONG_QUEST:
               _loc2_ = LangUtil.get("QUEST_TRACKER_ITME_RENDERER_HUSONG") + _loc2_;
               break;
            case QuestInfoData.BANGHUI_QUEST:
               _loc2_ = LangUtil.get("QUEST_TRACKER_ITME_RENDERER_BANGHUI") + _loc2_;
         }
         _loc2_ = "[" + this._quest.requestLevel + "]" + _loc2_;
         if(this._quest.isLoopQuest() || this._quest.questType == QuestInfoData.LOOP_QUEST || this._quest.isHuSongQuest())
         {
            _loc2_ += "(" + this._quest.order + "/" + this._quest.totalOrder + ")";
         }
         this._label.useHandCursor = false;
         var _loc3_:String = "";
         var _loc4_:String = "";
         switch(this._quest.status)
         {
            case QuestInfoData.STATUS_NOT_ACCEPTED:
               this._label.color = UIConfig.UI_BLUE;
               _loc4_ = StringTool.getNpcNameWidthMapName(this._quest.npcId);
               this._findNpc = this._quest.npcId;
               _loc3_ += CN.QUEST_TRACKER_ITME_RENDERER_JIE_RENWU + "<font color=\'#00ff00\'><a href=\"event:" + NPC + "\">" + _loc4_ + "</a></font>";
               break;
            case QuestInfoData.STATUS_ACCEPTED:
               this._label.color = UIConfig.UI_WHITE;
               _loc3_ = this._quest.require;
               if(this._quest.questType == QuestInfoData.WEEKLY_QUEST)
               {
                  _loc3_ += CN.QUEST_TRACKER_ITME_RENDERER_JIANGDI_NANDU;
               }
               else if(this._quest.questType == QuestInfoData.DAILY_QUEST)
               {
                  _loc3_ += "<font color=\'#00ff00\'><a href=\'event:daily\'>" + LangUtil.get("BUTTON_LI_JI_WAN_CHENG") + "</a></font>";
               }
               else if(this._quest.questType == QuestInfoData.BANGHUI_QUEST)
               {
                  _loc3_ += "<font color=\'#00ff00\'><a href=\'event:familly\'>" + LangUtil.get("BUTTON_LI_JI_WAN_CHENG") + "</a></font>";
               }
               break;
            case QuestInfoData.STATUS_COMPLETED:
               this._label.color = UIConfig.UI_GREEN;
               _loc4_ = StringTool.getNpcNameWidthMapName(this._quest.endNpcId);
               this._findNpc = this._quest.endNpcId;
               _loc3_ = this._quest.require;
               _loc3_ += CN.QUEST_TRACKER_ITME_RENDERER_HUIFU_RENWU + "<font color=\'#00ff00\'><a href=\"event:" + NPC + "\">" + _loc4_ + "</a></font>";
               if(this._quest.questType == QuestInfoData.DAILY_QUEST)
               {
                  _loc3_ += "<br/><font color=\'#00ff00\'><a href=\'event:daily\'>" + LangUtil.get("BUTTON_LI_JI_WAN_CHENG") + "</a></font>";
               }
               else if(this._quest.questType == QuestInfoData.WEEKLY_QUEST)
               {
                  _loc3_ += "<br/>" + CN.QUEST_TRACKER_ITME_RENDERER_JIANGDI_NANDU;
               }
               else if(this._quest.questType == QuestInfoData.BANGHUI_QUEST)
               {
                  _loc3_ += "<br/><font color=\'#00ff00\'><a href=\'event:familly\'>" + LangUtil.get("BUTTON_LI_JI_WAN_CHENG") + "</a></font>";
               }
         }
         if(this._quest.questType == QuestInfoData.DAILY_QUEST || this._quest.questType == QuestInfoData.WEEKLY_QUEST)
         {
            this._label.color = UIConfig.UI_BLUE;
         }
         this._label.text = _loc2_;
         this._requireField = new StructuredText("<font color=\'#ffffff\'>" + _loc3_ + "</font>",160,true,true,true);
         this._requireField.filters = BaseUtil.getGlowFilter();
         this._requireField.y = this._label.height;
         addChild(this._requireField);
         this._requireField.addEventListener(TextLinkEvent.LINK,this.clickTextHandler,false,0,true);
         var _loc5_:Number = this._label.height;
         if(this._requireField)
         {
            _loc5_ += this._requireField.textfield.textHeight + 2;
         }
         else
         {
            _loc5_ += 2;
         }
         this.itemHeight = _loc5_;
      }
      
      private function clickTextHandler(param1:TextLinkEvent) : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc2_:String = param1.text.substr(0,3);
         var _loc3_:String = param1.text.substr(3);
         if(_loc2_ == MOB)
         {
            if(QuestInfoData(this._quest).status == QuestInfoData.STATUS_COMPLETED)
            {
               this._findNpc = this._quest.endNpcId;
               if([MovementAction.ATTACK,MovementAction.stab1,MovementAction.stab2,MovementAction.stab3].indexOf(API.player.movementAction) != -1)
               {
                  API.player.movementAction = MovementAction.STAND;
               }
               API.characterHandler.MovePlayerToNpc(this._findNpc);
            }
            else
            {
               _loc4_ = _loc3_.indexOf("-");
               _loc5_ = int(parseInt(_loc3_.substring(0,_loc4_)));
               _loc6_ = int(parseInt(_loc3_.substring(_loc4_ + 1)));
               API.ui.qusetClickText(2,_loc5_,_loc6_);
            }
         }
         if(param1.text == NPC)
         {
            if([MovementAction.ATTACK,MovementAction.stab1,MovementAction.stab2,MovementAction.stab3].indexOf(API.player.movementAction) != -1)
            {
               API.player.movementAction = MovementAction.STAND;
            }
            API.characterHandler.MovePlayerToNpc(this._findNpc);
         }
         else if(param1.text == "daily")
         {
            if(this._quest.questType == QuestInfoData.DAILY_QUEST)
            {
               QuestDataManager.getInstance().finishOneDailyQuest(this._quest.questId);
            }
            else
            {
               QuestDataManager.getInstance().showDailyQuestView(this._quest);
            }
         }
         else if(param1.text == "familly")
         {
            if(this._quest.questType == QuestInfoData.BANGHUI_QUEST)
            {
               FamillyQuestManager.getInstance().finishOneFamillyQuest(this._quest.questId);
            }
         }
         if(QuestInfoData(this._quest).questType == QuestInfoData.DAILY_QUEST || QuestInfoData(this._quest).questType == QuestInfoData.WEEKLY_QUEST)
         {
            WaiGuaHandler.getInstance().popUpTuiJianWidnow();
         }
      }
   }
}

