package com.mxw.map.data
{
   import com.mxw.common.gameCommon.utils.XMLUtil;
   
   public class MapInfo
   {
      
      public var mobRate:Number;
      
      public var link:int;
      
      public var hideMinimap:int;
      
      public var swim:int;
      
      public var protectItem:*;
      
      public var decHP:int;
      
      public var returnMap:int;
      
      public var mapDesc:String;
      
      public var VRBottom:int = -2147483648;
      
      public var mapName:String;
      
      public var town:int;
      
      public var reqLevel:int;
      
      public var copyreq:Object;
      
      public var onUserEnter:String;
      
      public var everlast:int;
      
      public var cloud:int;
      
      public var onFirstUserEnter:String;
      
      public var streetName:String;
      
      public var VRRight:int = -2147483648;
      
      public var help:String;
      
      public var blockPBossChange:int;
      
      public var bgm:String;
      
      public var mapMark:String;
      
      public var personalShop:int;
      
      public var version:int;
      
      public var fieldType:String;
      
      public var noMapCmd:int;
      
      public var fieldLimit:int;
      
      public var VRLeft:int = -2147483648;
      
      public var forcedReturn:int;
      
      public var timeLimit:int;
      
      public var moveLimit:int;
      
      public var fly:int;
      
      public var VRTop:int = -2147483648;
      
      public var timeMob:Object;
      
      public function MapInfo()
      {
         super();
      }
      
      public static function fromObject(param1:Object) : MapInfo
      {
         var _loc3_:String = null;
         var _loc2_:MapInfo = new MapInfo();
         for(_loc3_ in param1)
         {
            _loc2_[_loc3_] = param1[_loc3_];
         }
         return _loc2_;
      }
      
      public static function fromXML(param1:XML) : MapInfo
      {
         var _loc2_:MapInfo = new MapInfo();
         _loc2_.version = XMLUtil.readInt(param1,"version");
         _loc2_.cloud = XMLUtil.readInt(param1,"cloud");
         _loc2_.town = XMLUtil.readInt(param1,"town");
         _loc2_.mobRate = XMLUtil.readInt(param1,"mobRate");
         _loc2_.bgm = XMLUtil.readString(param1,"bgm");
         _loc2_.returnMap = XMLUtil.readInt(param1,"returnMap");
         _loc2_.mapDesc = XMLUtil.readString(param1,"mapDesc");
         _loc2_.forcedReturn = XMLUtil.readInt(param1,"forcedReturn");
         _loc2_.hideMinimap = XMLUtil.readInt(param1,"hideMinimap");
         _loc2_.moveLimit = XMLUtil.readInt(param1,"moveLimit");
         _loc2_.mapMark = XMLUtil.readString(param1,"mapMark");
         _loc2_.swim = XMLUtil.readInt(param1,"swim");
         _loc2_.fieldLimit = XMLUtil.readInt(param1,"fieldLimit");
         _loc2_.VRTop = XMLUtil.readInt(param1,"VRTop");
         _loc2_.VRLeft = XMLUtil.readInt(param1,"VRLeft");
         _loc2_.VRBottom = XMLUtil.readInt(param1,"VRBottom");
         _loc2_.VRRight = XMLUtil.readInt(param1,"VRRight");
         return _loc2_;
      }
   }
}

