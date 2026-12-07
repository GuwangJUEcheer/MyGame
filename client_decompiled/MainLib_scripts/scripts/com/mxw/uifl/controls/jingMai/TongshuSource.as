package com.mxw.uifl.controls.jingMai
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class TongshuSource
   {
      
      public var _zhufuzhi:int;
      
      public var _isStartMove:Boolean;
      
      public var _count:int;
      
      public var _curSageData:Object;
      
      private var _clearTimeOut:int = -1;
      
      public var _isZidong:Boolean;
      
      public var _stage:int;
      
      public function TongshuSource()
      {
         super();
      }
      
      public static function getInstance() : TongshuSource
      {
         return InstanceManager.createSingletonInstance(TongshuSource);
      }
      
      public function getXielunyanStage(param1:int) : Boolean
      {
         if(this._stage >= param1)
         {
            return true;
         }
         return false;
      }
      
      public function onXieLunYan_updateZhuFu(param1:int) : void
      {
         this._zhufuzhi = param1;
         API.ui.content.charWindow.updateTishengTongshuView();
      }
      
      public function onXieLunYan_updateStatus(param1:int, param2:int) : void
      {
         this._stage = param1;
         this._count = param2;
         this._curSageData = StringTool.getXielunyanFromType(param1);
         API.ui.content.charWindow.updateTongshuView();
      }
      
      public function onXieLunYan_stageupResult(param1:int, param2:Boolean) : void
      {
         if(this._isZidong && param1 == 0)
         {
            API.ui.addNotice(param2 ? LangUtil.get("XIELUNYAN_JIANYI") : CN.COMMON_JIN_JIE_FAIL_PRPMPT);
            if(this._clearTimeOut != -1)
            {
               clearTimeout(this._clearTimeOut);
               this._clearTimeOut = -1;
            }
            this._clearTimeOut = setTimeout(this.requestXinLunyan,1000);
         }
         else
         {
            if(param1 == 1)
            {
               API.ui.addNotice(param2 ? LangUtil.get("USE_XIELUNYAN_CHENGGONG") : CN.COMMON_JIN_JIE_SUCCESS_PRPMPT);
               API.ui.content.charWindow.tishengPanel.onCloseBtnClick(null);
            }
            else if(param1 == 0)
            {
               API.ui.addNotice(param2 ? LangUtil.get("XIELUNYAN_JIANYI") : CN.COMMON_JIN_JIE_FAIL_PRPMPT);
            }
            API.ui.content.charWindow.tishengPanel.setZidongBtnText(TishengTongshuPanel.ZIDONG_TYPE1);
         }
      }
      
      private function requestXinLunyan() : void
      {
         API.ui.content.charWindow.tishengPanel.requestXinLunyan();
      }
   }
}

