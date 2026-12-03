package com.mxw.map.data
{
   public class Portal
   {
      
      public var y:int;
      
      public var delay:int;
      
      public var pt:int;
      
      public var oid:int;
      
      public var script:String;
      
      public var onlyOnce:int;
      
      public var horizontalImpact:int;
      
      public var id:int;
      
      public var hideTooltip:int;
      
      public var image:String;
      
      public var x:int;
      
      public var tm:int;
      
      public var tn:String;
      
      public var pn:String;
      
      public function Portal()
      {
         super();
      }
      
      public static function fromObject(param1:String, param2:Object) : Portal
      {
         var _loc4_:String = null;
         var _loc3_:Portal = new Portal();
         for(_loc4_ in param2)
         {
            _loc3_[_loc4_] = param2[_loc4_];
         }
         _loc3_.id = parseInt(param1);
         return _loc3_;
      }
      
      public static function fromXML(param1:XML) : Portal
      {
         var xml:XML = param1;
         var ret:Portal = new Portal();
         ret.pn = xml.string.(@name == "pn").@value;
         ret.pt = xml.int.(@name == "pt").@value;
         ret.x = xml.int.(@name == "x").@value;
         ret.y = xml.int.(@name == "y").@value;
         ret.tm = xml.int.(@name == "tm").@value;
         ret.tn = xml.string.(@name == "tn").@value;
         ret.delay = xml.int.(@name == "delay").@value;
         ret.script = xml.string.(@name == "script").@value;
         ret.hideTooltip = xml.int.(@name == "hideTooltip").@value;
         ret.onlyOnce = xml.int.(@name == "onlyOnce").@value;
         return ret;
      }
   }
}

