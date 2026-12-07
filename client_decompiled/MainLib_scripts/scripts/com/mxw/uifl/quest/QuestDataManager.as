package com.mxw.uifl.quest
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.CharacterConfig;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.Int32List;
   import com.mxw.data.quest.QuestStatusInfo;
   import com.mxw.game.world.handlers.WaiGuaHandler;
   import com.mxw.roles.enums.MovementAction;
   import com.mxw.skills.effects.Effect;
   import com.mxw.skills.effects.EffectHandler;
   import com.mxw.skills.effects.EffectInfo;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.controls.MessageTipPane2;
   import com.mxw.uifl.controls.component.RefreshDailyQuestWindow;
   import com.mxw.uifl.controls.famillyquest.FamillyQuestManager;
   import com.mxw.uifl.controls.famillyquest.FamillyQuestWindow;
   import com.mxw.uifl.controls.husong.HuSongQuestManager;
   import com.mxw.uifl.quest.data.BasicQuestInfoData;
   import com.mxw.uifl.quest.data.QuestInfoData;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.utils.Dictionary;
   import flash.utils.getTimer;
   
   public class QuestDataManager
   {
      
      public static var currQuest:QuestInfoData;
      
      public static const TAB_NOT_ACCEPTED:int = 0;
      
      public static const TAB_ACCEPTED:int = 1;
      
      public var openNodes:Dictionary = new Dictionary(true);
      
      private var _lastDailyOrder:int = -1;
      
      public var startQuestions:Array = [];
      
      private var _finishQuestYuanBao:int = 5;
      
      private var questIDs:Array = [1213,1204];
      
      public var currentTree:int = -1;
      
      public var isShowQuestTrackWindow:Boolean = true;
      
      public var startSelectedItem:Object;
      
      public var loadQuests:Array = [];
      
      public var waitQuestions:Array = [];
      
      private var _lastTime:int = 0;
      
      public var waitSelectedItem:Object;
      
      private var _isInitStart:Boolean = false;
      
      private var _dailyQuest:int;
      
      public var showFinishQuestWindow:Boolean = true;
      
      public var showRefreshQuestWindow:Boolean = true;
      
      public function QuestDataManager()
      {
         super();
         this.currentTree = TAB_ACCEPTED;
      }
      
      public static function getInstance() : QuestDataManager
      {
         return InstanceManager.createSingletonInstance(QuestDataManager);
      }
      
      public function getQuestType(param1:int) : String
      {
         var _loc2_:Object = PicTool.getQuestObject(param1);
         return ObjectAccessor.getFromObject(_loc2_,["info","type"]);
      }
      
      public function finishedQuest(param1:int, param2:String) : QuestInfoData
      {
         var _loc8_:QuestInfoData = null;
         var _loc3_:int = int(this.startQuestions.length);
         var _loc4_:QuestInfoData = null;
         var _loc5_:int = 0;
         while(_loc5_ < _loc3_)
         {
            _loc8_ = this.startQuestions[_loc5_];
            if(_loc8_.questId == param1)
            {
               _loc4_ = _loc8_;
               this.startQuestions.splice(_loc5_,1);
               break;
            }
            _loc5_++;
         }
         if(_loc4_)
         {
            _loc4_.finishedTime = param2;
            if(_loc4_.questType == QuestInfoData.DAILY_QUEST)
            {
               API.ui.content.setDOShow(UIConfig.REFRESH_DAILY_QUEST_WINDOW,false);
            }
            else if(_loc4_.questType == QuestInfoData.BANGHUI_QUEST)
            {
               API.ui.content.setDOShow(UIConfig.FAMILLY_QUEST_WINDOW,false);
            }
            if(API.ui.content.questWindow)
            {
               API.ui.content.questWindow.handData(_loc4_,param2);
            }
            if(API.ui.content.questTrackerWindow)
            {
               API.ui.content.questTrackerWindow.removeData(_loc4_.questId,TAB_ACCEPTED);
            }
            API.ui.content.removeQuestRightTips(MessageTipPane2.TYPE_ACCEPT_QUEST,_loc4_.questId);
            API.ui.content.removeQuestRightTips(MessageTipPane2.TYPE_FINISH_QUEST,_loc4_.questId);
            WaiGuaHandler.getInstance().onQuestInfoChanged(_loc4_);
         }
         var _loc6_:EffectInfo = new EffectInfo("Effect_questClear",API.player.x,API.player.y,null,null,false);
         var _loc7_:Effect = new Effect(_loc6_);
         EffectHandler.getInstance().add(_loc7_);
         return null;
      }
      
      public function onQuestProgessUpdate(param1:int, param2:int, param3:String, param4:Object) : QuestInfoData
      {
         var _loc8_:QuestInfoData = null;
         var _loc5_:int = int(this.startQuestions.length);
         var _loc6_:QuestInfoData = null;
         var _loc7_:int = 0;
         while(_loc7_ < _loc5_)
         {
            _loc8_ = this.startQuestions[_loc7_];
            if(_loc8_.questId == param1)
            {
               _loc6_ = _loc8_;
               _loc6_.onQuestProgessUpdate(param2,param3,param4);
               break;
            }
            _loc7_++;
         }
         if(_loc6_ != null)
         {
            if(this.questIDs.indexOf(_loc6_.questId) != -1 && CharacterConfig.getInstance().closeCommitQuest == false)
            {
               this.zhuGeKill(_loc6_,param4);
            }
            this.updateQuestView(_loc6_);
         }
         WaiGuaHandler.getInstance().onQuestInfoChanged(_loc6_);
         return _loc6_;
      }
      
      public function changeQuest(param1:BasicQuestInfoData, param2:Boolean) : void
      {
         var _loc3_:Object = ImgUtil.getImg(ImgType.Etc,"QuestLoop");
         var _loc4_:int = int(API.dataCenter.isBagExistItem(_loc3_.itemid));
         API.ui.content.showEnlargeWindow();
         API.ui.content.enlargeWindow.setData(1,3,0,_loc3_.itemid,{
            "isTiSheng":param2,
            "quest":param1
         });
      }
      
      public function getIndexById(param1:int, param2:Array) : int
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Object = null;
         if(param2)
         {
            _loc3_ = int(param2.length);
            _loc4_ = 0;
            while(_loc4_ < _loc3_)
            {
               _loc5_ = param2[_loc4_] as Object;
               if(_loc5_.questId == param1)
               {
                  return _loc4_;
               }
               _loc4_++;
            }
         }
         return -1;
      }
      
      public function onStartedQuestList(param1:Array) : void
      {
         var _loc4_:QuestStatusInfo = null;
         var _loc5_:QuestInfoData = null;
         this.startQuestions = new Array();
         var _loc2_:int = int(param1.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = param1[_loc3_];
            _loc5_ = new QuestInfoData(_loc4_.questId);
            _loc5_.updateQuest(_loc4_);
            this.startQuestions.push(_loc5_);
            _loc3_++;
         }
         if(API.ui.content.questWindow)
         {
            API.ui.content.questWindow.setData(this.startQuestions);
         }
         if(API.ui.content.questTrackerWindow)
         {
            API.ui.content.questTrackerWindow.setQuests(this.startQuestions,TAB_ACCEPTED);
         }
         if(!this._isInitStart)
         {
            this._isInitStart = true;
            this.getWaitQuestions();
         }
      }
      
      public function getWaitQuestions() : void
      {
         API.client.requestCanStartQuestInfo();
      }
      
      public function transferQuestionInfoToXML(param1:QuestInfoData) : XML
      {
         return <question questId={param1.questId} label={this.getQuestNameString(param1)}/>;
      }
      
      public function startQuest(param1:int) : QuestInfoData
      {
         var _loc6_:QuestInfoData = null;
         var _loc7_:RefreshDailyQuestWindow = null;
         var _loc2_:QuestInfoData = new QuestInfoData(param1);
         _loc2_.update();
         this.deleteQuest(param1,this.startQuestions);
         this.startQuestions.push(_loc2_);
         _loc2_.status = QuestInfoData.STATUS_ACCEPTED;
         currQuest = _loc2_;
         var _loc3_:int = int(this.waitQuestions.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc6_ = this.waitQuestions[_loc4_];
            if(_loc6_.questId == param1)
            {
               this.waitQuestions.splice(_loc4_,1);
               break;
            }
            _loc4_++;
         }
         if(API.ui.content.questTrackerWindow)
         {
            API.ui.content.questTrackerWindow.removeData(_loc2_.questId,TAB_NOT_ACCEPTED);
            API.ui.content.questTrackerWindow.addQueset(_loc2_,TAB_ACCEPTED);
         }
         var _loc5_:Array = _loc2_.getQuestPoint();
         if(!_loc2_.isLoopQuest() && _loc5_ != null)
         {
            API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_ACCEPT_QUEST,_loc2_);
         }
         if(API.ui.content.questWindow)
         {
            API.ui.content.questWindow.acceptData(param1,_loc6_);
         }
         if(_loc2_.questType == QuestInfoData.DAILY_QUEST)
         {
            API.ui.content.setDOShow(UIConfig.REFRESH_DAILY_QUEST_WINDOW,true);
            _loc7_ = API.ui.content.windowMap[UIConfig.REFRESH_DAILY_QUEST_WINDOW];
            _loc7_.quest = _loc2_;
         }
         else if(_loc2_.questType == QuestInfoData.WEEKLY_QUEST)
         {
            API.ui.content.setDOShow(UIConfig.DAILY_QUEST_WINDOW,true);
            API.ui.content.dailyQuestWidow.quest = _loc2_;
         }
         else if(_loc2_.questType == QuestInfoData.HUSONG_QUEST)
         {
            HuSongQuestManager.getInstance().quest = _loc2_;
            HuSongQuestManager.getInstance().startHuSongNow();
         }
         else if(_loc2_.questType == QuestInfoData.BANGHUI_QUEST)
         {
            FamillyQuestManager.getInstance().openFamillyQuestWindow();
            FamillyQuestManager.getInstance().startFamillyQuest(_loc2_);
         }
         WaiGuaHandler.getInstance().onQuestInfoChanged(_loc6_);
         return _loc2_;
      }
      
      public function onCanStartQuestList(param1:Int32List) : void
      {
         var _loc4_:QuestInfoData = null;
         var _loc5_:QuestInfoData = null;
         var _loc6_:Boolean = false;
         var _loc7_:int = 0;
         this.waitQuestions = new Array();
         var _loc2_:int = int(param1.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = new QuestInfoData(param1[_loc3_]);
            _loc6_ = false;
            _loc7_ = 0;
            while(_loc7_ < this.startQuestions.length)
            {
               _loc5_ = this.startQuestions[_loc7_];
               if(_loc5_.questId == _loc4_.questId)
               {
                  _loc6_ = true;
                  break;
               }
               _loc7_++;
            }
            if(!_loc6_)
            {
               this.waitQuestions.push(_loc4_);
            }
            _loc3_++;
         }
         if(API.ui.content.questWindow)
         {
            API.ui.content.questWindow.setUnacceptData(this.waitQuestions);
         }
         if(API.ui.content.questTrackerWindow)
         {
            API.ui.content.questTrackerWindow.setQuests(this.waitQuestions,TAB_NOT_ACCEPTED);
         }
      }
      
      public function giveUpQuest(param1:int) : QuestInfoData
      {
         var _loc5_:QuestInfoData = null;
         var _loc2_:int = int(this.startQuestions.length);
         var _loc3_:QuestInfoData = null;
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc5_ = this.startQuestions[_loc4_];
            if(_loc5_.questId == param1)
            {
               _loc3_ = _loc5_;
               this.startQuestions.splice(_loc4_,1);
               this.deleteQuest(param1,this.waitQuestions);
               this.waitQuestions.push(_loc3_);
               _loc3_.status = QuestInfoData.STATUS_NOT_ACCEPTED;
               break;
            }
            _loc4_++;
         }
         if(_loc3_)
         {
            if(API.ui.content.questWindow)
            {
               API.ui.content.questWindow.giveUpData(_loc3_);
            }
            if(API.ui.content.questTrackerWindow)
            {
               API.ui.content.questTrackerWindow.removeData(_loc3_.questId,TAB_ACCEPTED);
               API.ui.content.questTrackerWindow.addQueset(_loc3_,TAB_NOT_ACCEPTED);
            }
            API.ui.content.removeQuestRightTips(MessageTipPane2.TYPE_ACCEPT_QUEST,_loc3_.questId);
            API.ui.content.removeQuestRightTips(MessageTipPane2.TYPE_FINISH_QUEST,_loc3_.questId);
            if(_loc3_.questType == QuestInfoData.DAILY_QUEST)
            {
               API.ui.content.setDOShow(UIConfig.REFRESH_DAILY_QUEST_WINDOW,false);
            }
            else if(_loc3_.questType == QuestInfoData.WEEKLY_QUEST)
            {
               API.ui.content.setDOShow(UIConfig.DAILY_QUEST_WINDOW,false);
            }
            else if(_loc3_.questType == QuestInfoData.HUSONG_QUEST)
            {
               HuSongQuestManager.getInstance().huSongQuestOver();
            }
            else if(_loc3_.questType == QuestInfoData.BANGHUI_QUEST)
            {
               API.ui.content.setDOShow(UIConfig.FAMILLY_QUEST_WINDOW,false);
            }
            WaiGuaHandler.getInstance().onQuestInfoChanged(_loc3_);
         }
         return null;
      }
      
      public function onNPCTalkGeneral(param1:int, param2:String, param3:Object) : void
      {
         var _loc4_:* = API.ui.content;
         if(param3 != null && param3.hasOwnProperty("commit"))
         {
            _loc4_.setDOShow(UIConfig.QUEST_ITEM_HAND_WINDOW,true);
            if(_loc4_.questItemHandWindow)
            {
               _loc4_.questItemHandWindow.setData(param2,param3);
            }
         }
         else if(param3 != null && param3.hasOwnProperty("url"))
         {
            Util.goURL(param3["url"],"_blank");
         }
         else
         {
            _loc4_.onNPCTalkGeneral(param1,param2,param3);
         }
         WaiGuaHandler.getInstance().autoTalkToNpc(param1,param3);
      }
      
      private function sureFinishOneDailyQuest(param1:Object) : void
      {
         if(param1 == null)
         {
            return;
         }
         QuestDataManager.getInstance().showFinishQuestWindow = !param1;
         API.client.requestQuestLoopComplete(this._dailyQuest);
      }
      
      public function getPlaces(param1:Array) : Array
      {
         var _loc3_:BasicQuestInfoData = null;
         var _loc4_:int = 0;
         var _loc5_:Object = null;
         if(this.loadQuests.length > 0)
         {
            return [];
         }
         var _loc2_:Array = [];
         for each(_loc3_ in param1)
         {
            _loc4_ = 0;
            while(_loc4_ < _loc2_.length)
            {
               if(_loc3_.category.order == _loc2_[_loc4_].order)
               {
                  ++_loc2_[_loc4_].count;
                  break;
               }
               _loc4_++;
            }
            if(_loc4_ == _loc2_.length)
            {
               _loc5_ = new Object();
               _loc5_.name = _loc3_.category.name;
               _loc5_.order = _loc3_.category.order;
               _loc5_.count = 1;
               _loc2_.push(_loc5_);
            }
         }
         _loc2_.sortOn("order");
         return _loc2_;
      }
      
      private function zhuGeKill(param1:QuestInfoData, param2:Object) : void
      {
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:Array = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         if(param1 == null)
         {
            return;
         }
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         for(_loc5_ in param2)
         {
            _loc3_ += int(param2[_loc5_].count);
            if(int(param2[_loc5_].curr) >= 1)
            {
               _loc4_ += 1;
            }
         }
         for(_loc6_ in param2)
         {
            if(int(param2[_loc6_].curr) < int(param2[_loc6_].count))
            {
               _loc7_ = param1.getQuestPoint();
               if(_loc7_ != null)
               {
                  _loc8_ = int(_loc7_[2]);
                  _loc9_ = -1;
                  _loc9_ = int(_loc6_);
                  if([MovementAction.ATTACK,MovementAction.stab1,MovementAction.stab2,MovementAction.stab3].indexOf(API.player.movementAction) != -1)
                  {
                     API.player.movementAction = MovementAction.STAND;
                  }
                  param1.gotoMonsterPoint(2,_loc9_,_loc8_);
               }
               break;
            }
         }
         if(_loc4_ >= _loc3_)
         {
            if([MovementAction.ATTACK,MovementAction.stab1,MovementAction.stab2,MovementAction.stab3].indexOf(API.player.movementAction) != -1)
            {
               API.player.movementAction = MovementAction.STAND;
            }
            param1.gotoMonsterPoint(3,param1.endNpcId,_loc8_);
         }
      }
      
      public function findHuSongQuest() : QuestInfoData
      {
         var _loc1_:QuestInfoData = null;
         for each(_loc1_ in this.waitQuestions)
         {
            if(_loc1_.isHuSongQuest())
            {
               return _loc1_;
            }
         }
         for each(_loc1_ in this.startQuestions)
         {
            if(_loc1_.isHuSongQuest())
            {
               return _loc1_;
            }
         }
         return null;
      }
      
      public function getQuestNameString(param1:QuestInfoData) : String
      {
         var _loc2_:String = "";
         if(param1 is QuestInfoData)
         {
            _loc2_ = "[" + param1.requestLevel + "]" + param1.name;
            if(param1.isLoopQuest() || param1.questType == QuestInfoData.LOOP_QUEST || param1.isHuSongQuest())
            {
               _loc2_ += "(" + param1.order + "/" + param1.totalOrder + ")";
            }
            if(param1.status == QuestInfoData.STATUS_NOT_ACCEPTED)
            {
               _loc2_ = "<font color=\'#1e90ff\'>" + _loc2_ + LangUtil.get("QUEST_WEIJIE") + "</font>";
            }
            else if(param1.status == QuestInfoData.STATUS_ACCEPTED)
            {
               _loc2_ = "<font color=\'#ffffff\'>" + _loc2_ + LangUtil.get("QUEST_JINXINGZHONG") + "</font>";
            }
            else if(param1.status == QuestInfoData.STATUS_COMPLETED)
            {
               _loc2_ = "<font color=\'#00ff00\'>" + _loc2_ + LangUtil.get("QUEST_KEJIAO") + "</font>";
            }
         }
         else
         {
            _loc2_ = param1.name + (param1.order + 1);
         }
         return _loc2_;
      }
      
      public function getQuestionById(param1:int, param2:Array) : QuestInfoData
      {
         var _loc3_:int = this.getIndexById(param1,param2);
         if(_loc3_ != -1)
         {
            return param2[_loc3_];
         }
         return null;
      }
      
      public function loadOneQuestCompelete(param1:int) : void
      {
         var _loc3_:* = undefined;
         var _loc2_:int = this.loadQuests.indexOf(param1);
         if(_loc2_ != -1)
         {
            this.loadQuests.splice(_loc2_,1);
            if(this.loadQuests.length == 0)
            {
               _loc3_ = API.ui.content.questWindow;
               if(_loc3_)
               {
                  _loc3_.updateTree();
               }
               if(API.ui.content.questTrackerWindow)
               {
                  API.ui.content.questTrackerWindow.drawList();
               }
            }
         }
      }
      
      public function onQuestProgessUpdateAll(param1:QuestStatusInfo) : QuestInfoData
      {
         var _loc6_:QuestInfoData = null;
         var _loc2_:Array = param1.status == QuestInfoData.STATUS_NOT_ACCEPTED ? this.waitQuestions : this.startQuestions;
         var _loc3_:int = int(_loc2_.length);
         var _loc4_:QuestInfoData = null;
         var _loc5_:int = 0;
         while(_loc5_ < _loc3_)
         {
            _loc6_ = _loc2_[_loc5_];
            if(_loc6_.questId == param1.questId)
            {
               _loc4_ = _loc6_;
               _loc4_.updateQuest(param1);
               break;
            }
            _loc5_++;
         }
         if(_loc4_)
         {
            this.updateQuestView(_loc4_);
            WaiGuaHandler.getInstance().onQuestInfoChanged(_loc4_);
         }
         return _loc4_;
      }
      
      public function getQuestsWithItem(param1:int) : Array
      {
         var _loc3_:QuestInfoData = null;
         var _loc4_:Object = null;
         var _loc2_:Array = new Array();
         for each(_loc3_ in API.dataCenter.startedQuestInfos)
         {
            for each(_loc4_ in _loc3_.items)
            {
               if(_loc4_["id"] == param1)
               {
                  _loc4_.finishedNum = _loc3_.getItemCount(param1);
                  _loc3_.update();
                  _loc2_.push(_loc3_);
                  break;
               }
            }
         }
         return _loc2_;
      }
      
      private function updateQuestView(param1:QuestInfoData) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:RefreshDailyQuestWindow = null;
         var _loc4_:FamillyQuestWindow = null;
         if(param1)
         {
            if(param1.questType == QuestInfoData.WEEKLY_QUEST)
            {
               if(API.ui.content.dailyQuestWidow)
               {
                  API.ui.content.dailyQuestWidow.updateDailyQuestWindow(param1);
               }
            }
            else if(param1.questType == QuestInfoData.DAILY_QUEST)
            {
               _loc3_ = API.ui.content.windowMap[UIConfig.REFRESH_DAILY_QUEST_WINDOW];
               if(_loc3_)
               {
                  _loc3_.quest = param1;
               }
            }
            else if(param1.questType == QuestInfoData.HUSONG_QUEST)
            {
               HuSongQuestManager.getInstance().quest = param1;
               if(param1.status == QuestInfoData.STATUS_COMPLETED)
               {
                  HuSongQuestManager.getInstance().huSongQuestcomplete();
               }
            }
            else if(param1.questType == QuestInfoData.BANGHUI_QUEST)
            {
               _loc4_ = API.ui.content.windowMap[UIConfig.FAMILLY_QUEST_WINDOW];
               if(_loc4_)
               {
                  FamillyQuestManager.getInstance().startFamillyQuest(param1);
               }
            }
            _loc2_ = API.ui.content.questWindow;
            if(_loc2_)
            {
               _loc2_.updateCurrentQuest(param1);
            }
            if(API.ui.content.questTrackerWindow)
            {
               API.ui.content.questTrackerWindow.updateQueset(param1,param1.status == QuestInfoData.STATUS_NOT_ACCEPTED ? TAB_NOT_ACCEPTED : TAB_ACCEPTED);
            }
         }
      }
      
      public function tiShengQuestEncourage(param1:BasicQuestInfoData) : void
      {
         API.client.requestQuestActLevelIncrease(param1.questId);
      }
      
      public function getQuestRequireLevel(param1:int) : int
      {
         var _loc2_:Object = PicTool.getQuestObject(param1);
         return ObjectAccessor.getFromObject(_loc2_,["check","0","lvmin"]);
      }
      
      public function showCompleteTip(param1:QuestInfoData) : void
      {
         API.ui.content.removeQuestRightTips(MessageTipPane2.TYPE_ACCEPT_QUEST,param1.questId);
         API.ui.content.removeQuestRightTips(MessageTipPane2.TYPE_FINISH_QUEST,param1.questId);
         API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_FINISH_QUEST,param1);
      }
      
      public function showDailyMessageTip(param1:QuestInfoData) : void
      {
         if(param1.isLoopQuest() && param1.status == QuestInfoData.STATUS_ACCEPTED && this._lastDailyOrder != param1.order && this._lastDailyOrder != 20)
         {
            API.ui.content.showMessageTipPane2(MessageTipPane2.TYPE_ACCEPT_QUEST,param1);
            this._lastDailyOrder = param1.order;
         }
      }
      
      private function deleteQuest(param1:int, param2:Array) : void
      {
         var _loc5_:QuestInfoData = null;
         var _loc3_:int = int(param2.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = param2[_loc4_];
            if(_loc5_.questId == param1)
            {
               param2.splice(_loc4_,1);
               break;
            }
            _loc4_++;
         }
      }
      
      public function showOverQuest(param1:int) : void
      {
         var _loc2_:ByteArrayImage = new ByteArrayImage();
         var _loc3_:Object = ImgUtil.getImg(ImgType.Etc,"effects");
         _loc3_ = ObjectAccessor.getFromObject(_loc3_,["questOverTip","0"]);
         _loc2_.data = ObjectAccessor.getFromObject(_loc3_,"value");
         _loc2_.origin = ObjectAccessor.getFromObject(_loc3_,"origin");
         _loc2_.x = Config.STAGE_WIDTH / 2;
         _loc2_.y = 50;
         _loc2_.mouseChildren = _loc2_.mouseEnabled = false;
         API.stage.addChild(_loc2_);
         _loc2_.alpha = 0;
         this._lastTime = getTimer();
         _loc2_.addEventListener(Event.ENTER_FRAME,this.onShowOverHand);
         var _loc4_:QuestInfoData = this.getQuestionById(param1,this.startQuestions);
         if(Boolean(_loc4_) && _loc4_.status == QuestInfoData.STATUS_COMPLETED)
         {
            this.showCompleteTip(_loc4_);
         }
      }
      
      public function jiangDiQuestDifficuty(param1:BasicQuestInfoData) : void
      {
         API.client.requestQuestReqLevelDecrease(param1.questId);
      }
      
      public function showDailyQuestView(param1:QuestInfoData) : void
      {
         if(API.ui.content.questWindow == null)
         {
            API.ui.content.setDOShow(UIConfig.MQUESTION_WINDOW,true);
         }
         API.ui.content.questWindow.showDailyQuestView(param1);
      }
      
      public function finishOneDailyQuest(param1:int) : void
      {
         var _loc2_:String = null;
         this._dailyQuest = param1;
         if(this.showFinishQuestWindow)
         {
            _loc2_ = CN.replaceString(LangUtil.get("RIHUAN_FINISH_QUEST_TIP"),this._finishQuestYuanBao);
            MDialog.showCheckBoxDialog(_loc2_,false,this.sureFinishOneDailyQuest,LangUtil.get("YIZHI_ZHAO_HUAN_NPC_DILOG_CHECK_TEXT"));
         }
         else
         {
            this.sureFinishOneDailyQuest(true);
         }
      }
      
      private function onShowOverHand(param1:Event) : void
      {
         var _loc2_:int = getTimer() - this._lastTime;
         var _loc3_:DisplayObject = param1.currentTarget as DisplayObject;
         if(_loc2_ < 500)
         {
            _loc3_.alpha += 0.1;
            return;
         }
         if(_loc2_ >= 500 && _loc2_ <= 3500)
         {
            _loc3_.alpha = 1;
            return;
         }
         if(_loc2_ > 3500 && _loc2_ < 4500)
         {
            _loc3_.alpha -= 0.1;
            return;
         }
         if(_loc2_ >= 4500)
         {
            _loc3_.parent.removeChild(_loc3_);
            _loc3_.removeEventListener(Event.ENTER_FRAME,this.onShowOverHand);
            _loc3_ = null;
         }
      }
   }
}

