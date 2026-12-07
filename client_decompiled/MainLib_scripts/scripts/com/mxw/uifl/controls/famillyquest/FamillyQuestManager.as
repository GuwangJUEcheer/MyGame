package com.mxw.uifl.controls.famillyquest
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.quest.data.BasicQuestInfoData;
   import com.mxw.uifl.quest.data.QuestInfoData;
   
   public class FamillyQuestManager
   {
      
      public var showFinishQuestWindow:Boolean = true;
      
      public var showRefreshQuestWindow:Boolean = true;
      
      private var _finishQuestYuanBao:int = 5;
      
      private var _famillyQuest:int;
      
      public function FamillyQuestManager()
      {
         super();
      }
      
      public static function getInstance() : FamillyQuestManager
      {
         return InstanceManager.createSingletonInstance(FamillyQuestManager);
      }
      
      public function openFamillyQuestWindow() : void
      {
         API.ui.content.showFamillyQuestWindow();
      }
      
      private function sureFinishOneFamillyQuest(param1:Object) : void
      {
         if(param1 == null)
         {
            return;
         }
         this.showFinishQuestWindow = !param1;
         API.client.requestQuestLoopComplete(this._famillyQuest);
      }
      
      public function startFamillyQuest(param1:QuestInfoData) : void
      {
         var _loc2_:FamillyQuestWindow = API.ui.content.windowMap[UIConfig.FAMILLY_QUEST_WINDOW];
         if(_loc2_)
         {
            _loc2_.quest = param1;
         }
      }
      
      public function finishOneFamillyQuest(param1:int) : void
      {
         var _loc2_:String = null;
         this._famillyQuest = param1;
         if(this.showFinishQuestWindow)
         {
            _loc2_ = CN.replaceString(LangUtil.get("FAMILLY_FINISH_QUEST_TIP"),this._finishQuestYuanBao);
            MDialog.showCheckBoxDialog(_loc2_,false,this.sureFinishOneFamillyQuest,LangUtil.get("YIZHI_ZHAO_HUAN_NPC_DILOG_CHECK_TEXT"));
         }
         else
         {
            this.sureFinishOneFamillyQuest(true);
         }
      }
      
      public function refreshFamillyQuest(param1:BasicQuestInfoData) : void
      {
         API.client.requestQuestActLevelIncrease(param1.questId);
      }
   }
}

