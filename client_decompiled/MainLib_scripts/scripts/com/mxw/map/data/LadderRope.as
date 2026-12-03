package com.mxw.map.data
{
   public class LadderRope
   {
      
      public var y1:int;
      
      public var l:int;
      
      public var page:int;
      
      public var uf:int;
      
      public var x:int;
      
      public var y2:int;
      
      public var id:int;
      
      public function LadderRope()
      {
         super();
      }
      
      public static function fromObject(param1:Object) : LadderRope
      {
         var _loc3_:String = null;
         var _loc2_:LadderRope = new LadderRope();
         for(_loc3_ in param1)
         {
            _loc2_[_loc3_] = param1[_loc3_];
         }
         return _loc2_;
      }
      
      public static function fromXML(param1:XML) : LadderRope
      {
         var xml:XML = param1;
         var ret:LadderRope = new LadderRope();
         ret.id = int(xml.imgdir.@name);
         ret.l = int(xml.int.(@name == "l").@value);
         ret.uf = int(xml.int.(@name == "uf").@value);
         ret.x = int(xml.int.(@name == "x").@value);
         ret.y1 = int(xml.int.(@name == "y1").@value);
         ret.y2 = int(xml.int.(@name == "y2").@value);
         ret.page = int(xml.int.(@name == "page").@value);
         return ret;
      }
   }
}

