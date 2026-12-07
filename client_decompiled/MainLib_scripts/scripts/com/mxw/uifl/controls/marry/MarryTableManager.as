package com.mxw.uifl.controls.marry
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.flower.FlowerCharInfo;
   import com.mxw.data.marry.MarryTableInfo;
   import com.mxw.game.world.handlers.MarryTableHandler;
   import com.mxw.uifl.base.controls.MDialog;
   import com.mxw.uifl.controls.CueGird;
   import com.mxw.uifl.events.CueEvent;
   import com.mxw.uifl.uiManage.CueManage;
   import com.mxw.uifl.utils.TraceUtil;
   import flash.geom.Point;
   
   public class MarryTableManager
   {
      
      public static var fgMarryPos:Array;
      
      public static var ptMarryPos:Array;
      
      public static var hmMarryPos:Array;
      
      public static const MARRY_PUTONG:int = 1;
      
      public static const MARRY_FUGUI:int = 2;
      
      public static const MARRY_HAOMEN:int = 3;
      
      public static var marryName:Array = [LangUtil.get("MARRY_CANJIA_PUTONG"),LangUtil.get("MARRY_CANJIA_FUGUI"),LangUtil.get("MARRY_CANJIA_HAOHUA")];
      
      private var _senderObj:Object;
      
      public var canJiaWinid:int;
      
      public var curTableid:int;
      
      public var minMoney:int;
      
      public var isSongHongBao:Boolean;
      
      public var receiveName:String;
      
      public var useExp:int;
      
      public var nPlayerName:String = "";
      
      public var useZq:int;
      
      public var curChannel:int;
      
      public var curRenshu:int;
      
      public var curPid:int;
      
      public var hbCount:int;
      
      public var flowerid:int;
      
      public var rosebuleid:int;
      
      public var receiveID:int;
      
      public var renci:int;
      
      public var hbArrList:Array;
      
      public var marryCannel:int;
      
      public var shouyi:int;
      
      public var shengyu:int;
      
      public var isMaryyHelp:Boolean;
      
      public var mPlayerName:String = "";
      
      public var receiveFace:int;
      
      public var receiveLevel:int;
      
      public var youHaoDu:int;
      
      public var mPlayerId:int = -1;
      
      public var nPlayerId:int = -1;
      
      public var marryType:int;
      
      public function MarryTableManager()
      {
         super();
      }
      
      public static function getInstance() : MarryTableManager
      {
         return InstanceManager.createSingletonInstance(MarryTableManager);
      }
      
      public function requestLingQuHongBao(param1:int) : void
      {
         API.client.requestLingQuHongBao(param1);
      }
      
      public function requestSongHongBao(param1:int, param2:int, param3:int) : void
      {
         API.client.requestSongHongBao(param1,param2,param3);
      }
      
      private function randomPos(param1:int, param2:int) : Point
      {
         var _loc3_:Point = null;
         var _loc4_:int = param2;
         switch(param1)
         {
            case MarryTableManager.MARRY_PUTONG:
               _loc3_ = ptMarryPos[_loc4_];
               break;
            case MarryTableManager.MARRY_FUGUI:
               _loc3_ = fgMarryPos[_loc4_];
               break;
            case MarryTableManager.MARRY_HAOMEN:
               _loc3_ = hmMarryPos[_loc4_];
         }
         return _loc3_;
      }
      
      public function requestMarryList() : void
      {
         API.client.requestMarryList();
      }
      
      public function receiveAddMarryTable(param1:Array) : void
      {
         var _loc2_:uint = 0;
         var _loc3_:MarryTableInfo = null;
         var _loc4_:Point = null;
         param1.sortOn("marryTable_id",Array.NUMERIC | Array.DESCENDING);
         this.initMarryTablePos();
         while(_loc2_ < param1.length)
         {
            _loc3_ = param1[_loc2_];
            _loc4_ = this.randomPos(_loc3_.marry_type,_loc2_);
            _loc3_.x = _loc4_.x;
            _loc3_.y = _loc4_.y;
            TraceUtil.debugTrace("-----------------");
            TraceUtil.debugTrace(_loc3_.marryTable_id + "pos:x=" + _loc3_.x + "  y:=" + _loc3_.y);
            TraceUtil.debugTrace("-----------------");
            _loc2_++;
         }
         MarryTableHandler.getInstance().addMarryTable(param1);
      }
      
      public function requestZengHua(param1:int, param2:int) : void
      {
         API.client.Friend_requestSendFlower(param1,param2);
      }
      
      public function receiveHongBaoCount(param1:int, param2:int) : void
      {
         this.hbCount = param1;
         this.minMoney = param2;
         if(API.ui.content.marryCanJiaWindow)
         {
            API.ui.content.marryCanJiaWindow.updateView();
         }
         else
         {
            this.openMarryCanJiaWindow(true,true);
         }
      }
      
      public function requestMarryJuBan(param1:int, param2:int) : void
      {
         API.client.requestJuBanMarry(param1,param2);
      }
      
      public function openMarryZengHuaWindow(param1:int, param2:String, param3:int, param4:int) : void
      {
         this.receiveID = param1;
         this.receiveName = param2;
         this.receiveFace = param3;
         this.receiveLevel = param4;
         var _loc5_:Object = ImgUtil.getImg(ImgType.Etc,"flower");
         if(_loc5_)
         {
            this.flowerid = ObjectAccessor.getFromObject(_loc5_,["itemid"]);
            this.rosebuleid = ObjectAccessor.getFromObject(_loc5_,["rosebuleid"]);
         }
         this.requestFlowerWindowInfo(param1);
      }
      
      private function requestFlowerWindowInfo(param1:int) : void
      {
         API.client.requestFlowerInfo(param1);
      }
      
      public function receiveFlower(param1:Object) : void
      {
         var _loc2_:CueGird = null;
         this._senderObj = param1;
         if(param1.senderId != API.dataCenter.stats.id)
         {
            if(param1.receiverId == API.dataCenter.stats.id)
            {
               _loc2_ = CueManage.getInstance().addMsg(CueGird.TYPE_XIANHUA,param1);
               if(_loc2_)
               {
                  _loc2_.addEventListener(CueEvent.XIANHUA_RECEIVE,this.xianhuaHandler,false,0,true);
               }
            }
         }
      }
      
      public function receiveLingQuHongBao(param1:int, param2:int, param3:int, param4:Array) : void
      {
         this.renci = param1;
         this.shouyi = param2;
         this.shengyu = param3;
         this.hbArrList = param4;
         this.openMarryHongBaoWindow();
      }
      
      public function requestCanJiaMarryTable(param1:int, param2:int, param3:int) : void
      {
         this.curPid = param1;
         this.curTableid = param2;
         this.curChannel = param3;
         API.client.requestCanJiaMarryTable(param1,param2,param3);
      }
      
      public function openMarryCanJiaWindow(param1:Boolean, param2:Boolean) : void
      {
         this.isSongHongBao = param2;
         API.ui.content.showMarryCanJiaWindow(param1);
      }
      
      public function receiveMarryList(param1:Array) : void
      {
         if(API.ui.content.troopWindow)
         {
            this.mPlayerId = -1;
            this.nPlayerId = -1;
            this.mPlayerName = "";
            this.nPlayerName = "";
            API.ui.content.troopWindow.updateMarryList(param1);
         }
      }
      
      private function xianhuaHandler(param1:CueEvent) : void
      {
         var _loc5_:String = null;
         var _loc6_:Object = null;
         if(this.rosebuleid <= 0)
         {
            _loc6_ = ImgUtil.getImg(ImgType.Etc,"flower");
            if(_loc6_)
            {
               this.rosebuleid = ObjectAccessor.getFromObject(_loc6_,["rosebuleid"]);
            }
         }
         var _loc2_:String = param1.data.senderName;
         var _loc3_:int = int(param1.data.count);
         var _loc4_:int = int(param1.data.flowerid);
         if(_loc4_ == this.rosebuleid || _loc3_ == 99)
         {
            _loc5_ = CN.replaceString(LangUtil.get("ZENGHUA_RECEIVE_YAOJI_TIP"),_loc2_,_loc3_);
         }
         else
         {
            _loc5_ = CN.replaceString(LangUtil.get("ZENGHUA_RECEIVE_TIP"),_loc2_,_loc3_);
         }
         MDialog.showMessageDialog(_loc5_,API.stage);
      }
      
      private function initMarryTablePos() : void
      {
         var _loc4_:String = null;
         var _loc5_:Array = null;
         var _loc6_:uint = 0;
         var _loc7_:Point = null;
         var _loc8_:Array = null;
         ptMarryPos = [];
         fgMarryPos = [];
         hmMarryPos = [];
         var _loc1_:Object = ImgUtil.getImg(ImgType.Marry,"tableposition");
         if(_loc1_)
         {
            _loc4_ = ObjectAccessor.getFromObject(_loc1_,["pos"]) as String;
         }
         var _loc2_:Array = _loc4_.split("&");
         var _loc3_:uint = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc5_ = _loc2_[_loc3_].split("#");
            _loc6_ = 0;
            while(_loc6_ < _loc5_.length)
            {
               _loc7_ = new Point();
               _loc8_ = _loc5_[_loc6_].split(",");
               _loc7_.x = _loc8_[0];
               _loc7_.y = _loc8_[1];
               switch(_loc3_)
               {
                  case 0:
                     ptMarryPos.push(_loc7_);
                     break;
                  case 1:
                     fgMarryPos.push(_loc7_);
                     break;
                  case 2:
                     hmMarryPos.push(_loc7_);
               }
               _loc6_++;
            }
            _loc3_++;
         }
      }
      
      public function receiveRefreshFlowerWindow(param1:FlowerCharInfo) : void
      {
         var _loc2_:MyFlowerWindow = null;
         this.youHaoDu = param1.youhaodu;
         if(param1.cid == API.dataCenter.stats.id)
         {
            API.ui.content.setDOShow(UIConfig.MY_FLOWER_WINDOW,true);
            _loc2_ = API.ui.content.windowMap[UIConfig.MY_FLOWER_WINDOW];
            _loc2_.updateView(param1);
         }
         else
         {
            API.ui.content.setDOShow(UIConfig.MARRY_ZENGHUA_WINDOW,true);
            if(API.ui.content.marryZengHuaWindow)
            {
               API.ui.content.marryZengHuaWindow.updateView(param1);
            }
         }
      }
      
      public function openMarryHongBaoWindow() : void
      {
         API.ui.content.showMarryHongBaoWindow();
      }
      
      public function receiveCanJiaMarryTable(param1:int, param2:int, param3:int) : void
      {
         this.curRenshu = param1;
         this.useExp = param2;
         this.useZq = param3;
         if(API.ui.content.marryCanJiaWindow)
         {
            API.ui.content.marryCanJiaWindow.updateView();
         }
         else
         {
            this.openMarryCanJiaWindow(true,false);
         }
      }
      
      public function requestSongHongBaoCount(param1:int, param2:int) : void
      {
         API.client.requestSongHongBaoCount(param1,param2);
      }
      
      public function requestEatMarryTable(param1:int, param2:int, param3:int) : void
      {
         API.client.requestEatMarryTable(param1,param2,param3);
      }
      
      public function receiveMarryOver() : void
      {
         MarryTableHandler.getInstance().removeAll();
      }
      
      public function openMarryJuBanWindow(param1:Boolean) : void
      {
         this.isMaryyHelp = param1;
         API.ui.content.showMarryJuBanWindow();
      }
   }
}

