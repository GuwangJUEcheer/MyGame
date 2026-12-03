package com.mxw.app
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.uifl.utils.TraceUtil;
   import flash.external.ExternalInterface;
   
   public class AppHandler implements IAppHandler
   {
      
      private var _isConnected:Boolean = false;
      
      private var client:AppClient;
      
      public function AppHandler()
      {
         super();
      }
      
      public static function getInstance() : AppHandler
      {
         return InstanceManager.createSingletonInstance(AppHandler);
      }
      
      public function onConnectionLost(param1:String) : void
      {
         this._isConnected = false;
         TraceUtil.debugTrace(param1,"disconnected");
         API.waiGuaHandler.onConnectFail();
      }
      
      public function onCommand(param1:String, param2:String, param3:Array) : void
      {
         if(Boolean(API.waiGuaHandler.openWasai) && !this.isWasai())
         {
            return;
         }
         switch(param2)
         {
            case "start_quest":
               if(param3.length > 1)
               {
                  API.waiGuaHandler.autoTransfer = param3[1] == 1;
                  API.waiGuaHandler.useCash = param3[2] == 1;
               }
               API.waiGuaHandler.start(param3[0]);
               break;
            case "stop_quest":
               API.waiGuaHandler.stop(param3[0]);
               break;
            case "world_chat":
               API.waiGuaHandler.autoSendMsgWorld(param3[0]);
               break;
            case "auto_skill":
               API.waiGuaHandler.autoUpgradeSkill(param3[0] == 1);
               break;
            case "auto_xiuxing":
               API.waiGuaHandler.autoGetXiuXing(param3[0] == 1);
               break;
            case "switch_skill":
               API.waiGuaHandler.autoSwitchSkill(param3[0] == 1,param3[1]);
               break;
            case "auto_buyDrug":
               API.waiGuaHandler.autoBuyDrug = param3[0] == 1;
               break;
            case "auto_sellEquip":
               API.waiGuaHandler.autoSellEquip = param3[0] == 1;
               if(param3.length > 1)
               {
                  API.waiGuaHandler.equipAptitude = param3[1];
                  API.waiGuaHandler.equipStars = param3[2];
               }
               break;
            case "dazuo":
               if(Boolean(param3) && Boolean(param3.length > 0) && param3[0] == 2)
               {
                  API.waiGuaHandler.onOfflineDaZuo();
               }
               break;
            case "offline_chat":
               API.waiGuaHandler.onOfflineChat(param3[0] == 1,param3[1]);
         }
      }
      
      public function isWasai() : Boolean
      {
         var _loc2_:Boolean = false;
         var _loc1_:String = "(function () {" + "var regExp = new RegExp(\'Like Gecko\');" + "var wasai = 0;" + "if(regExp.test(navigator.userAgent) || window.external.isWasai()){" + "wasai = 1;" + "}" + "return wasai;" + "})();";
         if(ExternalInterface.available)
         {
            return ExternalInterface.call("eval",_loc1_) == 1;
         }
         return false;
      }
      
      public function connect() : void
      {
         if(!this._isConnected && this.isWasai())
         {
            this.client = new AppClient("localhost",9900);
            this.client.appHandler = this;
            this.client.connect();
         }
      }
      
      public function sendQuestStatus(param1:int, param2:int, param3:Boolean, param4:String) : void
      {
         if(param4 == "daily")
         {
            this.client.sendQuestStatusDaily(param1,param2,param3);
         }
         else if(param4 == "weekly")
         {
            this.client.sendQuestStatusWeekly(param1,param2,param3);
         }
      }
      
      private function getGameTitle() : String
      {
         var _loc2_:String = null;
         var _loc1_:String = "(function () {" + "var next = this;" + "while (next != null && next.parent != next) {" + "next = next.parent;" + "}" + "return next.document.title;" + "})();";
         if(ExternalInterface.available)
         {
            return ExternalInterface.call("eval",_loc1_);
         }
         return "";
      }
      
      public function onConnectionEstablished(param1:String) : void
      {
         TraceUtil.debugTrace(param1,"connceted");
      }
      
      public function onAuthSuccess(param1:String) : void
      {
         var charName:String = null;
         var charLevel:int = 0;
         var gameTitle:String = null;
         var clientName:String = param1;
         this._isConnected = true;
         TraceUtil.debugTrace(clientName,"onAuthSuccess");
         charName = API.dataCenter.stats.name;
         charLevel = int(API.dataCenter.stats.level);
         try
         {
            gameTitle = this.getGameTitle();
            this.client.sendGameInfo(charName,charLevel,gameTitle);
         }
         catch(e:Error)
         {
            client.sendGameInfo(charName,charLevel,e.message);
         }
         API.waiGuaHandler.onConnectSuccess();
      }
      
      public function get isConnected() : Boolean
      {
         return this._isConnected;
      }
   }
}

