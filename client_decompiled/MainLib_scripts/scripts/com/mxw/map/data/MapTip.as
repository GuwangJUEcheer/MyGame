package com.mxw.map.data
{
   import flash.geom.Rectangle;
   
   public class MapTip
   {
      
      public static const TYPE_MOUSE:int = 0;
      
      public static const TYPE_CHAR:int = 1;
      
      public var type:int = 0;
      
      public var index:int;
      
      public var mapId:int;
      
      public var y1:int;
      
      public var y2:int;
      
      public var cx1:int;
      
      public var cx2:int;
      
      public var rect:Rectangle = null;
      
      public var rectText:Rectangle = null;
      
      public var x1:int;
      
      public var x2:int;
      
      public var cy1:int;
      
      public var cy2:int;
      
      public function MapTip()
      {
         super();
      }
      
      public static function fromObject(param1:Object) : MapTip
      {
         var _loc3_:String = null;
         var _loc2_:MapTip = new MapTip();
         for(_loc3_ in param1)
         {
            _loc2_[_loc3_] = param1[_loc3_];
         }
         return _loc2_;
      }
      
      public function readChar(param1:Object) : void
      {
         var _loc2_:String = null;
         for(_loc2_ in param1)
         {
            this["c" + _loc2_] = param1[_loc2_];
         }
         this.type = TYPE_CHAR;
         this.rect = new Rectangle();
         this.rect.x = this.cx1;
         this.rect.y = this.cy1;
         this.rect.right = this.cx2;
         this.rect.bottom = this.cy2;
      }
   }
}

