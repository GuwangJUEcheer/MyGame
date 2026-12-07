package com.mxw.uifl.events
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   
   public class CashShopWindowEvent extends Event
   {
      
      public static const UI_FRIEND_LIST:String = "uiFriendList";
      
      public static const UI_BUY_BTN:String = "uibuyBtn";
      
      public static const UI_GIFR_BTN:String = "uigiftBtn";
      
      public static const UI_BUYCAR_BTN:String = "uibuyCarBtn";
      
      public static const UI_REMOVE_BTN:String = "uiRemoveBtn";
      
      public static const UI_SEARCH:String = "uiSearch";
      
      public static const UI_ITEM_PLY:String = "uiItemPly";
      
      public static const UI_PAY:String = "uipay";
      
      public static const UI_BT_CHECK:String = "uibtCheck";
      
      public static const UI_BT_COUPON:String = "uibtCoupon";
      
      public static const UI_BT_EXIT:String = "uibtExit";
      
      public static const UI_SEND_GIFT_FROM_LIST:String = "sendGiftFromList";
      
      public static const UI_SEND_GIFT_FROM_SHOP_CAR:String = "sendGiftFromShopCar";
      
      public static const REQUEST_CASH_ITEM_INFO:String = "requestCashItemInfo";
      
      public static const REQUEST_ITEM_LIST:String = "cashShopRequestItemList";
      
      public static const REQUEST_HOT:String = "cashShopRequestHot";
      
      public static const REQUEST_SEARCH:String = "cashShopRequestSearch";
      
      public static const REQUEST_SHOP_CAR_LIST:String = "requestShopCarList";
      
      public static const BUY_FROM_LIST:String = "buyFromList";
      
      public static const BUY_FROM_SHOP_CAR:String = "buyFromShopCar";
      
      public static const ADD_SHOP_CAR:String = "addShopCar";
      
      public static const REMOVE_FROM_SHOP_CAR:String = "removeFromShopCar";
      
      public static const SEND_GIFT:String = "sendGift";
      
      public static const PUT_IN_BAG:String = "putInBag";
      
      public static const EXTEND_BAG:String = "extendBag";
      
      public static const EXTEND_STORAGE:String = "extendStorage";
      
      public static const KEY_BOARD_EVENT:String = ":KeyboardEvent";
      
      public static const CHANGE_COUPON:String = "changeCoupon";
      
      public static const ITEM_DOUBLE_CLICK:String = "itemDoubelClick";
      
      public static const ITEM_DOUBLE_CLICK_PACK:String = "itemDoubelClickPack";
      
      public static const SEARCH:String = "search";
      
      public static const BT_COORDINATION:String = "btCoordination";
      
      public static const BT_BUY_AVATAR:String = "btBuyAvatar";
      
      public static const BT_DEFAUL_AVATAR:String = "btDefaulAvatar";
      
      public static const BT_TAKEOFF_AVATAR:String = "btTakeoffAvatar";
      
      public static const BUY_ITEM:String = "buyItem";
      
      public static const GIFT:String = "gift";
      
      public static const BUY_CART:String = "buyCart";
      
      public static const REMOVE_ITEM:String = "removeItem";
      
      public static const PAY:String = "pay";
      
      public static const BT_CHECK:String = "btCheck";
      
      public static const BT_COUPON:String = "btCoupon";
      
      public static const BT_EXIT:String = "btExit";
      
      public static const ADD_WINDOW:String = "addWindow";
      
      public static const UI_ADD_WINDOW:String = "uiAddWindow";
      
      public static const dispatcher:EventDispatcher = new EventDispatcher();
      
      public var quantity:int;
      
      public var extendNum:int;
      
      public var addressee:String;
      
      public var saying:String;
      
      public var name:String;
      
      public var id:int;
      
      public var indexEnd:int;
      
      public var keywords:String;
      
      public var data:Object;
      
      public var tradedIndex:int;
      
      public var categoryId:int;
      
      public var talking:String;
      
      public var price:int;
      
      public var shopType:int;
      
      public var priceEnd:int;
      
      public var serachArea:int;
      
      public var carIndex:int;
      
      public var priceBegin:int;
      
      public var sn:int;
      
      public var giftedPlayers:Array;
      
      public var isSelected:Boolean;
      
      public var itemType:int;
      
      public var indexBegin:int;
      
      public var buyCarIdArr:Array = [];
      
      public var icon:MovieClip;
      
      public function CashShopWindowEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

