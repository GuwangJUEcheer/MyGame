package com.mxw.uifl.controls.huodong.chunjiehuodong
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.UIMain2;
   import com.mxw.uifl.controls.acticon.CueGirdIcon;
   import com.mxw.uifl.controls.acticon.CueManageIcon;
   import com.mxw.uifl.events.CueEventIcon;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class ChunJieHuoDongManager
   {
      
      public var oldOnlineTime:Number;
      
      private var _uiMain2:UIMain2;
      
      private var _curGrid:CueGirdIcon;
      
      private var _time:int;
      
      public function ChunJieHuoDongManager()
      {
         super();
      }
      
      public static function getInstance() : ChunJieHuoDongManager
      {
         return InstanceManager.createSingletonInstance(ChunJieHuoDongManager);
      }
      
      private function removeCurGrid() : void
      {
         if(this._curGrid)
         {
            this._curGrid.destroy();
            this._curGrid = null;
         }
      }
      
      public function onSiQingManManResult(param1:int) : void
      {
         var _loc2_:ChunJieHuoDongWindow = this._uiMain2.windowMap[UIConfig.CHUNJIEHUODONG_WINDOW];
         if(_loc2_)
         {
            _loc2_.updateSiQingManManPanelView(param1);
         }
      }
      
      public function requestSiQingManManInfo() : void
      {
         API.client.requestJiQingManManInfo();
      }
      
      public function requestChunjieHuodong_requestSubmitMultigainCard() : void
      {
         API.client.requestChunjieHuodong_requestSubmitMultigainCard();
      }
      
      public function requestGetKillDaSheWanList() : void
      {
         API.client.requestChunjieHuodong_getKillDaSheWanList();
      }
      
      public function requestQianDaoInfo() : void
      {
         API.client.requestQianDaoInfo();
      }
      
      public function requestGetKillDaSheWanPrize() : void
      {
         API.client.requestChunjieHuodong_requestGetKillDaSheWanPrize();
      }
      
      public function openChunJieHuoDongWindow() : void
      {
         this._uiMain2 = API.ui.content;
         var _loc1_:ChunJieHuoDongWindow = this._uiMain2.windowMap[UIConfig.CHUNJIEHUODONG_WINDOW];
         if(!_loc1_)
         {
            this._uiMain2.setDOShow(UIConfig.CHUNJIEHUODONG_WINDOW,true);
         }
      }
      
      public function startChunJieHuoDong() : void
      {
         if(!this._curGrid)
         {
            this._curGrid = CueManageIcon.getInstance().addMsg(CueGirdIcon.TYPE_CHUNJIEHUODONG_ICON,null);
            if(this._curGrid)
            {
               this._curGrid.addEventListener(CueEventIcon.CHUNJIEHUODONG_ICON,this.onClickHandler,false,0,true);
            }
         }
      }
      
      private function onClickHandler(param1:CueEventIcon) : void
      {
         if(this._curGrid)
         {
            this._curGrid.removeFlash();
         }
         this.openChunJieHuoDongWindow();
      }
      
      public function onChujieHuodong_multigainCardInfoResult(param1:int, param2:int) : void
      {
         var _loc3_:ChunJieHuoDongWindow = this._uiMain2.windowMap[UIConfig.CHUNJIEHUODONG_WINDOW];
         if(_loc3_)
         {
            _loc3_.updateDoubleCardPanelView(param1,param2);
         }
      }
      
      public function onQianDaoResult(param1:Number, param2:Array, param3:Number, param4:Number, param5:Number, param6:Boolean) : void
      {
         clearTimeout(this._time);
         this._time = setTimeout(this.updateQianDaoNow,200,param1,param2,param3,param4,param5,param6);
      }
      
      public function requestGetMultigainCardInfo() : void
      {
         API.client.requestChunjieHuodong_requestGetMultigainCardInfo();
      }
      
      public function onChujieHuodong_chunJieQianDaoSuccess(param1:Boolean) : void
      {
         var _loc2_:ChunJieHuoDongWindow = null;
         if(param1)
         {
            _loc2_ = this._uiMain2.windowMap[UIConfig.CHUNJIEHUODONG_WINDOW];
            if(_loc2_)
            {
               _loc2_.updateQianDao();
            }
         }
      }
      
      private function updateQianDaoNow(param1:Number, param2:Array, param3:Number, param4:Number, param5:Number, param6:Boolean) : void
      {
         var _loc7_:ChunJieHuoDongWindow = this._uiMain2.windowMap[UIConfig.CHUNJIEHUODONG_WINDOW];
         if(_loc7_)
         {
            _loc7_.updateQianDaoPanelView(param1,param2,param3,param4,param5,param6);
         }
         this.oldOnlineTime = param5;
      }
      
      public function requestQianDaoTenDayPrize() : void
      {
         API.client.requestQianDaoTenDayPrize();
      }
      
      public function onChujieHuodong_killDaSheWanList(param1:Array, param2:int) : void
      {
         param1.sortOn("cnt",Array.NUMERIC);
         param1.reverse();
         var _loc3_:ChunJieHuoDongWindow = this._uiMain2.windowMap[UIConfig.CHUNJIEHUODONG_WINDOW];
         if(_loc3_)
         {
            _loc3_.updateDaSheWanPanelView(param1,param2);
         }
      }
      
      public function requestSiQingManManPrize() : void
      {
         API.client.requestLingQuJiQingManManPrize();
      }
      
      public function requestQianDaoOneDayPrize() : void
      {
         API.client.requestQianDaoOneDayPrize();
      }
   }
}

