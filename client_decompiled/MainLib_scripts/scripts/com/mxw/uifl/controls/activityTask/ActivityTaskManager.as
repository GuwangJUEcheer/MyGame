package com.mxw.uifl.controls.activityTask
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.map.Map;
   import com.mxw.uifl.base.controls.ProgramButton;
   import flash.utils.setTimeout;
   
   public class ActivityTaskManager
   {
      
      private var _birdTransfered:Boolean = false;
      
      private var _level:int = -1;
      
      private var _totalHuoyuedu:int = 0;
      
      private var _mapId:int;
      
      public var levelArr:Array = new Array();
      
      public var hasNew:Boolean;
      
      public var totalArr:Array = new Array();
      
      private var _countArr:Array = new Array();
      
      private var _NpcId:int;
      
      public function ActivityTaskManager()
      {
         super();
      }
      
      public static function getInstance() : ActivityTaskManager
      {
         return InstanceManager.createSingletonInstance(ActivityTaskManager);
      }
      
      public function updateGotLevel(param1:int) : void
      {
         this.hasNew = this._level < param1;
         this._level = param1;
         var _loc2_:ActivityTaskWindow = API.ui.content.windowMap[UIConfig.ACTIVITY_TASK_WINDOW];
         if(_loc2_)
         {
            _loc2_.updateGotLevel(param1);
         }
      }
      
      public function showPanel() : void
      {
         API.client.requestHuoyuedu_ShowPanel();
      }
      
      public function updateOneItem(param1:int, param2:int, param3:int) : void
      {
         this._countArr[param1 - 1] = param2;
         this._totalHuoyuedu += param3;
         if(this._level < 7 && this.levelArr[this._level + 1] <= this._totalHuoyuedu)
         {
            this.updateHuoyueduBtnMode(true);
         }
         this.updateShowPanel(this._countArr,this._level,this._totalHuoyuedu);
      }
      
      public function updateHuoyueduBtnMode(param1:Boolean) : void
      {
         var _loc2_:ProgramButton = API.ui.content.smallMapWindow.huoyueduBtn;
         if(_loc2_)
         {
            API.ui.content.smallMapWindow.setHuoyueduBtn(param1);
         }
      }
      
      public function requestGetGain() : void
      {
         API.client.requestHuoyuedu_requestGetGain();
      }
      
      public function startTransfer(param1:int, param2:int) : void
      {
         this._mapId = param2;
         this._NpcId = param1;
         this._birdTransfered = true;
         API.client.requestMoveToNpcMap(param1,param2);
      }
      
      public function onTransferSuccess() : void
      {
         var curMapid:int = Map.getInstance().data.id;
         if(this._birdTransfered && curMapid == this._mapId)
         {
            setTimeout(function():void
            {
               API.ui.qusetClickText(3,_NpcId,0);
            },2000);
         }
         this._birdTransfered = false;
      }
      
      public function updateShowPanel(param1:Array, param2:int, param3:int) : void
      {
         this._countArr = param1;
         this.hasNew = this._level < param2;
         this._level = param2;
         this._totalHuoyuedu = param3;
         var _loc4_:ActivityTaskWindow = API.ui.content.windowMap[UIConfig.ACTIVITY_TASK_WINDOW];
         if(_loc4_)
         {
            _loc4_.updateShowPanel(param1,param2,param3);
         }
      }
   }
}

