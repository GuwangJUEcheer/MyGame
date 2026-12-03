package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.common.ui.textParser.StructuredText;
   import com.mxw.common.ui.textParser.TextLinkEvent;
   import com.mxw.game.world.handlers.WaiGuaHandler;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import com.mxw.uifl.quest.QuestDataManager;
   import com.mxw.uifl.quest.data.QuestInfoData;
   import fl.containers.ScrollPane;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.TextEvent;
   
   public class MQuestionInfoPanel extends Sprite
   {
      
      private static const MOB:String = "mob";
      
      private var _nameDescBg:DisplayObject;
      
      private var _question:QuestInfoData;
      
      private var _height:Number;
      
      private var _width:Number;
      
      private var _status:int;
      
      private var _descBg:DisplayObject;
      
      private var _nameDescPanel:ScrollPane;
      
      private var _detailDescTextField:StructuredText;
      
      private var _questionDescPanel:ScrollPane;
      
      private var _descContainer:Sprite;
      
      private var _nameDescTextField:StructuredText;
      
      public function MQuestionInfoPanel(param1:Number, param2:Number)
      {
         super();
         this._width = param1;
         this._height = param2;
         this.createView();
         this.drawLayout(this._width,this._height);
      }
      
      private function createView() : void
      {
         this._nameDescBg = new MPane_background();
         addChild(this._nameDescBg);
         this._descBg = new MPane_background();
         addChild(this._descBg);
         this._questionDescPanel = new ScrollPane();
         this._questionDescPanel.horizontalScrollPolicy = "off";
         addChild(this._questionDescPanel);
         this._nameDescPanel = new ScrollPane();
         this._nameDescPanel.x = UIConfig.BORDER_GAP;
         this._nameDescPanel.y = UIConfig.BORDER_GAP;
         this._nameDescPanel.horizontalScrollPolicy = "off";
         addChild(this._nameDescPanel);
         this._questionDescPanel.focusEnabled = this._nameDescPanel.focusEnabled = false;
         this._descContainer = new Sprite();
         this._questionDescPanel.source = this._descContainer;
         this._questionDescPanel.x = UIConfig.CONTENT_GAP + UIConfig.BORDER_GAP;
      }
      
      private function textLinkHandler(param1:TextEvent) : void
      {
         if(param1.text == "down")
         {
            QuestDataManager.getInstance().changeQuest(this._question,false);
         }
         else if(param1.text == "up")
         {
            QuestDataManager.getInstance().changeQuest(this._question,true);
         }
         WaiGuaHandler.getInstance().popUpTuiJianWidnow();
      }
      
      private function drawView(param1:Event) : void
      {
         var _loc9_:String = null;
         var _loc10_:Object = null;
         var _loc11_:SimpleItemCell = null;
         var _loc12_:ItemData = null;
         if(param1)
         {
            this._question.removeEventListener(QuestInfoData.DATA_COMPELETE,this.drawView);
         }
         this.showContent(true);
         if(Boolean(this._nameDescTextField) && Boolean(this._nameDescTextField.parent))
         {
            this._nameDescTextField.parent.removeChild(this._nameDescTextField);
         }
         if(this._detailDescTextField)
         {
            this._detailDescTextField.removeEventListener(TextEvent.LINK,this.textLinkHandler);
         }
         while(this._descContainer.numChildren > 0)
         {
            this._descContainer.removeChildAt(0);
         }
         var _loc2_:Array = [this._question.descNotAccepted,this._question.descAccepted,this._question.descCompleted];
         var _loc3_:String = "";
         var _loc4_:String = "";
         _loc4_ = CN.QUEST_NAME;
         _loc4_ = _loc4_ + (this._question.parent ? this._question.parent : this._question.name + "<br/>");
         _loc4_ = _loc4_ + CN.QUEST_DESCRIPTION;
         _loc4_ = _loc4_ + _loc2_[this._question.status];
         if(this._status == QuestDataManager.TAB_ACCEPTED)
         {
            if(this._question.require)
            {
               _loc3_ = CN.QUEST_TRACK;
               if(this._question.questType == QuestInfoData.WEEKLY_QUEST)
               {
                  _loc9_ = this._question.difiiculty > 1 ? CN.QUEST_DIFFICULTY_DOWN : "";
                  _loc3_ += "   " + _loc9_ + CN.replaceString(CN.QUEST_CURRENT_MINIMUN,this._question.difiiculty);
               }
               _loc3_ += "<br/>　　" + this.insertZhiBiaoFu(this._question.require);
            }
            if(_loc3_)
            {
               _loc3_ += "<br/>";
            }
            _loc3_ += CN.HANDIN_NPC_QUEST;
            _loc3_ += "　　<font color=\'#1e90ff\'><a href=\"event:npc" + this._question.endNpcId + "\">" + StringTool.getNpcNameWidthMapName(this._question.endNpcId) + "</a></font><br/>";
         }
         else
         {
            _loc3_ = CN.MEET_NPC_QUEST;
            _loc3_ += "　　<font color=\'#1e90ff\'><a href=\"event:npc" + this._question.npcId + "\">" + StringTool.getNpcNameWidthMapName(this._question.npcId) + "</a></font><br/>";
         }
         if(Boolean(this._question.encourage) || this._question.encourageItems.length > 0)
         {
            _loc3_ += CN.QUEST_HORTATION;
            if(this._question.questType == QuestInfoData.WEEKLY_QUEST)
            {
               _loc9_ = this._question.richDegree < 10 && this._question.status != QuestInfoData.STATUS_NOT_ACCEPTED ? CN.HUIBAO_HORTATION : "";
               _loc3_ += "   " + _loc9_ + CN.replaceString(CN.QUEST_CURRENT_MAX,this._question.richDegree);
            }
            if(this._question.encourage)
            {
               _loc3_ += "<br/>　　" + this.insertZhiBiaoFu(this._question.encourage);
            }
         }
         if(this._question.questId >= 6007 && this._question.questId <= 6011)
         {
            if(_loc3_)
            {
               _loc3_ += "<br/>　　";
            }
            _loc3_ += "<font color=\'#00ff00\'>" + LangUtil.get("HUODONG_ERWAI_JIANGLI") + "</font>";
         }
         this._nameDescTextField = new StructuredText("<font color=\'#ffffff\'>" + _loc4_ + "</font>",this._nameDescPanel.width - 20,true,true,true);
         this._nameDescTextField.filters = BaseUtil.getGlowFilter();
         this._nameDescTextField.addEventListener(TextLinkEvent.LINK,this.clickTextHandler,false,0,true);
         this._nameDescPanel.source = this._nameDescTextField;
         this._nameDescPanel.update();
         this._detailDescTextField = new StructuredText("<font color=\'#ffffff\'>" + _loc3_ + "</font>",this._questionDescPanel.width - 15,true,true,true);
         this._detailDescTextField.filters = BaseUtil.getGlowFilter();
         this._detailDescTextField.addEventListener(TextLinkEvent.LINK,this.clickTextHandler,false,0,true);
         this._descContainer.addChild(this._detailDescTextField);
         if(this._question.questType == QuestInfoData.WEEKLY_QUEST)
         {
            this._detailDescTextField.addEventListener(TextEvent.LINK,this.textLinkHandler);
         }
         var _loc5_:Number = 24;
         var _loc6_:Number = this._detailDescTextField.y + this._detailDescTextField.height + 2;
         var _loc7_:int = int(this._question.encourageItems.length);
         var _loc8_:int = 0;
         while(_loc8_ < _loc7_)
         {
            _loc10_ = this._question.encourageItems[_loc8_];
            _loc11_ = new SimpleItemCell();
            _loc12_ = ItemFactory.createSingleItem(_loc10_.id);
            _loc12_.canTrade = false;
            _loc11_.itemData = _loc12_;
            _loc11_.label = _loc10_.count + "";
            _loc11_.x = _loc5_;
            _loc11_.y = _loc6_;
            this._descContainer.addChild(_loc11_);
            _loc5_ += _loc11_.width + 5;
            if(_loc5_ > this._questionDescPanel.width)
            {
               _loc5_ = 24;
               _loc6_ += _loc11_.height + 5;
            }
            _loc8_++;
         }
         this._questionDescPanel.update();
      }
      
      private function insertZhiBiaoFu(param1:String) : String
      {
         if(param1.charAt(param1.length - 1) == "\n")
         {
            param1 = param1.substr(0,param1.length - 1);
         }
         var _loc2_:RegExp = /\n/g;
         return param1.replace(_loc2_,"\n　　");
      }
      
      private function drawLayout(param1:Number, param2:Number) : void
      {
         this._nameDescBg.width = this._descBg.width = this._nameDescPanel.width = param1;
         this._nameDescBg.height = 116;
         this._descBg.y = this._nameDescBg.y + this._nameDescBg.height + 2;
         this._descBg.height = param2 - this._descBg.y;
         this._nameDescPanel.width = this._questionDescPanel.width = this._descBg.width - UIConfig.BORDER_GAP * 2;
         this._questionDescPanel.y = this._descBg.y + UIConfig.BORDER_GAP;
         this._questionDescPanel.x = UIConfig.BORDER_GAP;
         this._questionDescPanel.height = param2 - this._questionDescPanel.y - UIConfig.BORDER_GAP;
      }
      
      public function setQuestion(param1:QuestInfoData, param2:int) : void
      {
         if(param1)
         {
            this._question = param1;
            this._status = param2;
            if(this._question.isLoaded)
            {
               this.drawView(null);
            }
            else
            {
               this._question.addEventListener(QuestInfoData.DATA_COMPELETE,this.drawView);
            }
         }
      }
      
      private function clickTextHandler(param1:TextLinkEvent) : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc2_:String = param1.text.substr(0,3);
         var _loc3_:String = param1.text.substr(3);
         if(_loc2_ == MOB)
         {
            if(this._question.status == QuestInfoData.STATUS_COMPLETED)
            {
               _loc4_ = this._question.endNpcId;
               if([MovementAction.ATTACK,MovementAction.stab1,MovementAction.stab2,MovementAction.stab3].indexOf(API.player.movementAction) != -1)
               {
                  API.player.movementAction = MovementAction.STAND;
               }
               API.characterHandler.MovePlayerToNpc(_loc4_);
            }
            else
            {
               _loc5_ = _loc3_.indexOf("-");
               _loc6_ = parseInt(_loc3_.substring(0,_loc5_));
               _loc7_ = parseInt(_loc3_.substring(_loc5_ + 1));
               API.ui.qusetClickText(2,_loc6_,_loc7_);
            }
         }
      }
      
      public function showContent(param1:Boolean) : void
      {
         this._nameDescPanel.visible = param1;
         this._questionDescPanel.visible = param1;
      }
   }
}

