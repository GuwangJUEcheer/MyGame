package com.mxw.uifl.controls.huodong.kuafuchongzhi
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.kuafucharge.ChargeRankInfo;
   import com.mxw.data.kuafucharge.ItemInfo;
   import com.mxw.uifl.UIMain2;
   import com.mxw.uifl.controls.acticon.CueGirdIcon;
   import com.mxw.uifl.controls.acticon.CueManageIcon;
   import com.mxw.uifl.events.CueEventIcon;
   import flash.utils.setTimeout;
   
   public class KuaFuChargeManager
   {
      
      private var _uiMain2:UIMain2;
      
      private var _curGrid:CueGirdIcon;
      
      public function KuaFuChargeManager()
      {
         super();
      }
      
      public static function getInstance() : KuaFuChargeManager
      {
         return InstanceManager.createSingletonInstance(KuaFuChargeManager);
      }
      
      private function openKuaFuChargeWindow() : void
      {
         this._uiMain2 = API.ui.content;
         var _loc1_:KuaFuChargeWindow = this._uiMain2.windowMap[UIConfig.KUAFUCHARGE_WINDOW];
         if(!_loc1_)
         {
            this._uiMain2.setDOShow(UIConfig.KUAFUCHARGE_WINDOW,true);
         }
      }
      
      private function onClickHandler(param1:CueEventIcon) : void
      {
         if(this._curGrid)
         {
            this._curGrid.removeFlash();
         }
         this.openKuaFuChargeWindow();
      }
      
      private function removeCurGrid() : void
      {
         if(this._curGrid)
         {
            this._curGrid.destroy();
            this._curGrid = null;
         }
      }
      
      public function receiveChargeRankList(param1:Array) : void
      {
         var _loc4_:ChargeRankInfo = null;
         var _loc5_:uint = 0;
         var _loc6_:ItemInfo = null;
         param1.sortOn("jifen",Array.NUMERIC);
         var _loc2_:uint = 0;
         while(_loc2_ < param1.length)
         {
            _loc4_ = param1[_loc2_];
            _loc4_.rank = _loc2_ + 1;
            _loc4_.prizes = [];
            _loc5_ = 0;
            while(_loc5_ < 9)
            {
               _loc6_ = new ItemInfo();
               _loc6_.itemid = 4000006;
               _loc6_.count = 10;
               _loc4_.prizes.push(_loc6_);
               _loc5_++;
            }
            _loc2_++;
         }
         var _loc3_:KuaFuChargeWindow = this._uiMain2.windowMap[UIConfig.KUAFUCHARGE_WINDOW];
         if(_loc3_)
         {
            _loc3_.updateChargeRankView(param1);
         }
      }
      
      public function requestPrizeLingQuInfo() : void
      {
         var _loc5_:ItemInfo = null;
         var _loc1_:Array = [];
         var _loc2_:Array = [];
         var _loc3_:Array = [];
         var _loc4_:Array = [];
         var _loc6_:uint = 0;
         while(_loc6_ < 2)
         {
            _loc5_ = new ItemInfo();
            _loc5_.itemid = 4000006;
            _loc5_.count = 10;
            _loc1_.push(_loc5_);
            _loc6_++;
         }
         _loc6_ = 0;
         while(_loc6_ < 2)
         {
            _loc5_ = new ItemInfo();
            _loc5_.itemid = 4000006;
            _loc5_.count = 10;
            _loc2_.push(_loc5_);
            _loc6_++;
         }
         _loc6_ = 0;
         while(_loc6_ < 9)
         {
            _loc5_ = new ItemInfo();
            _loc5_.itemid = 4000006;
            _loc5_.count = 10;
            _loc3_.push(_loc5_);
            _loc6_++;
         }
         _loc6_ = 0;
         while(_loc6_ < 2)
         {
            _loc5_ = new ItemInfo();
            _loc5_.itemid = 4000006;
            _loc5_.count = 10;
            _loc4_.push(_loc5_);
            _loc6_++;
         }
         this.receivePrizeLingQuInfo(_loc1_,_loc2_,_loc3_,_loc4_);
      }
      
      public function requestChargeRankList() : void
      {
         API.client.requestKuaFuChargeRankInfo();
      }
      
      public function showKuaFuChargeIcon(param1:int) : void
      {
         if(param1 < 0 || Config.openKuaFuCharge == false)
         {
            return;
         }
         if(!this._curGrid)
         {
            this._curGrid = CueManageIcon.getInstance().addMsg(CueGirdIcon.TYPE_KUAFUCHARGE_ICON,null);
            if(this._curGrid)
            {
               this._curGrid.addEventListener(CueEventIcon.KUAFUCHARGE_ICON,this.onClickHandler,false,0,true);
            }
            setTimeout(this.removeCurGrid,param1 * 1000);
         }
      }
      
      public function receivePrizeLingQuInfo(param1:Array, param2:Array, param3:Array, param4:Array) : void
      {
         var _loc5_:KuaFuChargeWindow = this._uiMain2.windowMap[UIConfig.KUAFUCHARGE_WINDOW];
         if(_loc5_)
         {
            _loc5_.updatePrizeLingQuView(param1,param2,param3,param4);
         }
      }
   }
}

