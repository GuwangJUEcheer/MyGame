package com.mxw.map.data
{
   import com.mxw.common.gameCommon.utils.XMLUtil;
   
   public dynamic class MapObject
   {
      
      public var groupIndex:int;
      
      public var index:int;
      
      public var zM:int;
      
      public var l0:String;
      
      public var l1:String;
      
      public var l2:String;
      
      public var oS:String;
      
      public var f:int;
      
      public var x:int;
      
      public var y:int;
      
      public var z:int;
      
      public function MapObject()
      {
         super();
      }
      
      public static function fromObject(param1:Object) : MapObject
      {
         var _loc3_:String = null;
         var _loc2_:MapObject = new MapObject();
         for(_loc3_ in param1)
         {
            _loc2_[_loc3_] = param1[_loc3_];
         }
         return _loc2_;
      }
      
      public static function fromXML(param1:XML) : MapObject
      {
         var _loc2_:MapObject = new MapObject();
         _loc2_.x = XMLUtil.readInt(param1,"x");
         _loc2_.y = XMLUtil.readInt(param1,"y");
         _loc2_.z = XMLUtil.readInt(param1,"z");
         return _loc2_;
      }
   }
}

