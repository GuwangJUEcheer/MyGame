package com.mxw.uifl.controls.stall
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.data.stall.StallItemInfo;
   import com.mxw.game.ui.UI;
   
   public class StallDataManager
   {
      
      private static const MYTH_RAINBOW_LOG_MARKER:String = "[[ZBLH]]";
      
      public var stallLogs:String = "";
      
      public function StallDataManager()
      {
         super();
      }
      
      public static function getInstance() : StallDataManager
      {
         return InstanceManager.createSingletonInstance(StallDataManager);
      }
      
      public function onStallItemList(param1:int, param2:String, param3:String, param4:Array, param5:Array) : void
      {
         if(API.dataCenter.stats.id == param1)
         {
            UI.getInstance().content.showMyStallWindow();
            UI.getInstance().content.myStallWindow.setStall(param1,param2,param3,param4,param5);
         }
         else
         {
            UI.getInstance().content.showStallWindow();
            UI.getInstance().content.stallWindow.setStall(param1,param2,param3,param4,param5);
         }
      }
      
      public function onStallTeadeLog(param1:String, param2:String, param3:int, param4:int) : void
      {
         var _loc5_:Date = new Date();
         var _loc6_:* = "<font color=\'#999999\'>" + (_loc5_.hours < 10 ? "0" + _loc5_.hours : _loc5_.hours) + ":" + (_loc5_.minutes < 10 ? "0" + _loc5_.minutes : _loc5_.minutes + "") + ":" + (_loc5_.seconds < 10 ? "0" + _loc5_.seconds : _loc5_.seconds + "") + "</font>";
         if(param2.indexOf(MYTH_RAINBOW_LOG_MARKER) != -1)
         {
            param2 = param2.replace(MYTH_RAINBOW_LOG_MARKER,"");
            _loc6_ += "玩家<font color=\'#00B000\'>" + param1 + "</font>购买了" + ItemFactory.getMythRainbowGradientHtml(param2) + "道具，获得了<font color=\'#FF0000\'>" + param3 + "</font>块金币和<font color=\'#FF0000\'>" + param4 + "</font>个元宝";
         }
         else
         {
            _loc6_ += CN.replaceString(CN.STALLDATA_MANAGER_SAY,param1,param2,param3,param4);
         }
         if(this.stallLogs)
         {
            this.stallLogs += "<br/>";
         }
         this.stallLogs += _loc6_;
         if(UI.getInstance().content.myStallWindow)
         {
            UI.getInstance().content.myStallWindow.addLog(this.stallLogs);
         }
      }
      
      public function onStallRemoveItem(param1:int, param2:int) : void
      {
         if(param1 == API.dataCenter.stats.id)
         {
            if(UI.getInstance().content.myStallWindow)
            {
               UI.getInstance().content.myStallWindow.downShelf(param1,param2);
            }
         }
         else if(UI.getInstance().content.stallWindow)
         {
            UI.getInstance().content.stallWindow.downShelf(param1,param2);
         }
      }
      
      public function onStallAddItem(param1:StallItemInfo) : void
      {
         if(UI.getInstance().content.myStallWindow)
         {
            UI.getInstance().content.myStallWindow.upShelf(param1);
         }
      }
      
      public function onStallList(param1:int, param2:Array) : void
      {
         if(UI.getInstance().content.stallListWindow)
         {
            UI.getInstance().content.stallListWindow.setPageData(param1,param2);
         }
      }
   }
}

