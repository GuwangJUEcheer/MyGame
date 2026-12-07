package com.mxw.uifl.controls.activityoldplayer
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.uifl.controls.acticon.CueGirdIcon;
   import com.mxw.uifl.controls.acticon.CueManageIcon;
   import com.mxw.uifl.events.CueEventIcon;
   import flash.utils.setTimeout;
   
   public class OldPlayerActivityManager
   {
      
      public var qianDaoState:int;
      
      public var _data:Object;
      
      public var currDay:int;
      
      public var qianDaoDays:Array;
      
      public var currYear:int;
      
      public var friendChatNum:int;
      
      public var firstQianDaoDay:int;
      
      public var friNum:int;
      
      public var activityEndDay:int;
      
      public var onlineTime:int = -1;
      
      public var myChatNum:int;
      
      public var qianDaoLiBaoArr:Array;
      
      public var newFriendNum:int;
      
      public var haoYouLiBaoArr:Array;
      
      public var activityBeginDay:int;
      
      private const LEVEL:int = 50;
      
      public var currMonth:int;
      
      public var qianDaoTime:Number;
      
      public var finalLiBaoId:int;
      
      public function OldPlayerActivityManager()
      {
         super();
      }
      
      public static function getInstance() : OldPlayerActivityManager
      {
         return InstanceManager.createSingletonInstance(OldPlayerActivityManager);
      }
      
      public function getCurMonthDays(param1:int, param2:int) : int
      {
         var _loc3_:Array = new Array(31,28,31,30,31,30,31,31,30,31,30,31);
         if(param1 % 4 == 0 && param1 % 100 != 0 || param1 % 400 == 0)
         {
            _loc3_[1] = 29;
         }
         return _loc3_[param2];
      }
      
      public function requestCzHuodong_gainWildcard(param1:String, param2:String, param3:int) : void
      {
         API.client.requestCzHuodong_gainWildcard(param1,param2,param3);
      }
      
      private function updateData(param1:int, param2:Array) : void
      {
         var _loc3_:Number = NaN;
         var _loc4_:Date = null;
         this.qianDaoDays = [];
         this.qianDaoState = param1;
         for each(_loc3_ in param2)
         {
            _loc4_ = new Date(_loc3_);
            this.qianDaoDays.push(_loc4_.date);
         }
      }
      
      private function getBeginEndDay(param1:String) : int
      {
         var _loc2_:int = param1.indexOf(" ") - 2;
         var _loc3_:int = param1.indexOf(" ");
         return int(param1.substring(_loc2_,_loc3_));
      }
      
      public function onCzHuodong_updateWildcardStatus(param1:Object) : void
      {
         if(!param1)
         {
            return;
         }
         this._data = param1;
         if(this.chongZhiPane)
         {
            this.chongZhiPane.updateInfo();
         }
      }
      
      private function onClickHandler(param1:CueEventIcon) : void
      {
         CueGirdIcon(param1.target).removeFlash();
         API.ui.content.showOldPlayerActivityWindow();
      }
      
      public function onShowReturnActivityIcon(param1:int) : void
      {
         if(Config.openOldPlayerReturn)
         {
            if(API.dataCenter.stats.level >= this.LEVEL)
            {
               this.requestHuiGuiQianDaoGift(0);
               this.showOldPlayerActivityIcon(param1);
            }
         }
      }
      
      public function onReturnActivityManyFriendGiftUpdateStatus(param1:int, param2:int, param3:int, param4:int, param5:int, param6:Array) : void
      {
         this.newFriendNum = param2 < 0 ? 0 : param2;
         this.myChatNum = param3;
         this.friendChatNum = param4;
         this.friNum = param5;
         this.updateData(param1,param6);
         this.updatePanel();
      }
      
      public function get chongZhiPane() : ChongZhiHaoLiPane
      {
         if(API.ui.content.oldPlayerActivityWindow)
         {
            return API.ui.content.oldPlayerActivityWindow.chongZhiPane;
         }
         return null;
      }
      
      public function requestHaoYouDuoDuoGift(param1:int) : void
      {
         API.client.requestReturnActivityManyFriendGift(param1);
      }
      
      public function get haoYouHuiGui() : HaoYouDuoDuoPane
      {
         if(API.ui.content.oldPlayerActivityWindow)
         {
            return API.ui.content.oldPlayerActivityWindow.haoYouDuoDuo;
         }
         return null;
      }
      
      public function loadEtcConfig() : void
      {
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         this.qianDaoLiBaoArr = [];
         this.haoYouLiBaoArr = [];
         var _loc1_:Object = ImgUtil.getImg(ImgType.ReturnActivity,"returnActivity");
         if(_loc1_)
         {
            _loc1_ = ObjectAccessor.getFromObject(_loc1_,["checkIn","prize"]);
            if(_loc1_)
            {
               for(_loc2_ in _loc1_)
               {
                  if(_loc2_ == "final")
                  {
                     this.finalLiBaoId = _loc1_[_loc2_]["itemId"];
                  }
                  else
                  {
                     _loc3_ = {};
                     _loc3_["day"] = _loc2_;
                     _loc3_["itemId"] = _loc1_[_loc2_]["itemId"];
                     _loc3_["count"] = _loc1_[_loc2_]["itemCount"];
                     this.qianDaoLiBaoArr.push(_loc3_);
                  }
               }
               this.qianDaoLiBaoArr.sortOn("day");
            }
            _loc1_ = ImgUtil.getImg(ImgType.ReturnActivity,"returnActivity");
            _loc1_ = ObjectAccessor.getFromObject(_loc1_,["manyChat","prize"]);
            if(_loc1_)
            {
               _loc3_ = {};
               for(_loc2_ in _loc1_)
               {
                  switch(_loc2_)
                  {
                     case "itemId":
                        _loc3_["itemId"] = _loc1_[_loc2_];
                        break;
                     case "itemCount":
                        _loc3_["itemCount"] = _loc1_[_loc2_];
                  }
               }
               this.haoYouLiBaoArr.push(_loc3_);
            }
            _loc1_ = ImgUtil.getImg(ImgType.ReturnActivity,"returnActivity");
            _loc1_ = ObjectAccessor.getFromObject(_loc1_,["manyFriend","prize"]);
            if(_loc1_)
            {
               _loc3_ = {};
               for(_loc2_ in _loc1_)
               {
                  switch(_loc2_)
                  {
                     case "itemId":
                        _loc3_["itemId"] = _loc1_[_loc2_];
                        break;
                     case "itemCount":
                        _loc3_["itemCount"] = _loc1_[_loc2_];
                  }
               }
               this.haoYouLiBaoArr.push(_loc3_);
            }
            _loc1_ = ImgUtil.getImg(ImgType.ReturnActivity,"returnActivity");
            this.activityBeginDay = this.getBeginEndDay(ObjectAccessor.getFromObject(_loc1_,["beginTime"]));
            this.activityEndDay = this.getBeginEndDay(ObjectAccessor.getFromObject(_loc1_,["endTime"]));
         }
      }
      
      public function get huanYingHuiJia() : HuanYingHuiJiaPane
      {
         if(API.ui.content.oldPlayerActivityWindow)
         {
            return API.ui.content.oldPlayerActivityWindow.huanYingHuiJia;
         }
         return null;
      }
      
      private function showOldPlayerActivityIcon(param1:int) : void
      {
         var _loc2_:CueGirdIcon = CueManageIcon.getInstance().addMsg(CueGirdIcon.TYPE_OLDPLAYER_HUIGUI,null);
         if(_loc2_)
         {
            _loc2_.addEventListener(CueEventIcon.ACTIVETY_OLDPLAYER,this.onClickHandler,false,0,true);
            setTimeout(_loc2_.destroy,param1 * 1000);
         }
      }
      
      private function updatePanel() : void
      {
         if(this.oldPlayerWindow)
         {
            if(this.oldPlayerWindow.currPane)
            {
               if(this.oldPlayerWindow.currPane is MeiRiQianDaoPane)
               {
                  if(this.huiGuiQianDao)
                  {
                     this.huiGuiQianDao.update();
                  }
               }
               if(this.oldPlayerWindow.currPane is HaoYouDuoDuoPane)
               {
                  if(this.haoYouHuiGui)
                  {
                     this.haoYouHuiGui.update();
                  }
               }
            }
         }
      }
      
      public function onReturnActivityCheckInGiftUpdateStatus(param1:int, param2:int, param3:Number, param4:Array) : void
      {
         var _loc6_:Date = null;
         if(this.onlineTime != param2)
         {
            this.onlineTime = param2;
            this.qianDaoTime = param2;
         }
         this.updateData(param1,param4);
         var _loc5_:Date = new Date(param3);
         this.currYear = _loc5_.fullYear;
         this.currMonth = _loc5_.month;
         this.currDay = _loc5_.date;
         if(param4[0] > 0)
         {
            _loc6_ = new Date(param4[0]);
            this.firstQianDaoDay = _loc6_.date;
         }
         else
         {
            this.firstQianDaoDay = this.currDay;
         }
         this.updatePanel();
      }
      
      public function requestHuiGuiQianDaoGift(param1:int) : void
      {
         API.client.requestReturnActivityCheckInGift(param1);
      }
      
      public function get huiGuiQianDao() : MeiRiQianDaoPane
      {
         if(API.ui.content.oldPlayerActivityWindow)
         {
            return API.ui.content.oldPlayerActivityWindow.huiGuiQianDao;
         }
         return null;
      }
      
      public function get oldPlayerWindow() : OldPlayerActivityWindow
      {
         if(API.ui.content.oldPlayerActivityWindow)
         {
            return API.ui.content.oldPlayerActivityWindow;
         }
         return null;
      }
   }
}

