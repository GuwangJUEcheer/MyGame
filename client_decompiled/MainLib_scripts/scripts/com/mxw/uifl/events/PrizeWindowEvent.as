package com.mxw.uifl.events
{
   import flash.events.Event;
   
   public class PrizeWindowEvent extends Event
   {
      
      public static const GET_VIEW_GIFT:String = "getViewGift";
      
      public static const GET_LOGIN_GIFT:String = "getLoginGift";
      
      public static const GET_ONLINE_GIFT:String = "getOnlineGift";
      
      public static const QUERY_ONLINE_GIFT:String = "queryonlineGift";
      
      public static const GET_LIMIT_TIME_GIFT:String = "getLimitTimeGift";
      
      public static const REQUEST_QUERY_ACTIVITY:String = "requestQueryActivity";
      
      public static const GET_ACTIVITY:String = "getActivity";
      
      public static const GET_CHECKIN_GIFT:String = "getCheckIn";
      
      public static const QUERY_EVERYDAY_GIFT:String = "queryEverydayGift";
      
      public var giftId:int;
      
      public var days:int;
      
      public function PrizeWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

