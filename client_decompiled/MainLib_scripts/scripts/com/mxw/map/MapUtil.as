package com.mxw.map
{
   import com.mxw.common.gameCommon.utils.GeomUtil;
   import com.mxw.map.data.Foothold;
   import com.mxw.map.data.LadderRope;
   import flash.geom.Point;
   
   public class MapUtil
   {
      
      public function MapUtil()
      {
         super();
      }
      
      public static function hitLadderRope(param1:Point, param2:Point, param3:LadderRope, param4:Array = null) : Object
      {
         var _loc8_:Point = null;
         var _loc9_:GVector = null;
         var _loc10_:Array = null;
         var _loc11_:Foothold = null;
         var _loc5_:Object = {};
         var _loc6_:Boolean = false;
         _loc6_ = GeomUtil.segmentsHit(param1.y,param2.y + 4,param3.y1,param3.y2) && Math.abs(param2.x - param3.x) < 20;
         var _loc7_:Number = 1;
         if(param3.y1 > param1.y)
         {
            _loc7_ = 2;
         }
         if(param3.y2 < param2.y)
         {
            _loc7_ = 0;
         }
         _loc5_.hit = _loc6_;
         _loc5_.type = _loc7_;
         _loc5_.midFoothold = false;
         if(param4 != null && param1.y > param3.y1 && param1.y < param3.y2 && param2.y > param3.y1 && param2.y > param3.y2)
         {
            _loc8_ = param2.clone();
            _loc8_.y -= 5;
            _loc9_ = new GVector(param1,_loc8_);
            for each(_loc11_ in param4)
            {
               _loc10_ = GVector.findIntersectionAdvance(_loc9_,_loc11_.vector);
               if(_loc10_[1] < GVector.INFINATE)
               {
                  _loc5_.midFoothold = true;
                  break;
               }
            }
         }
         return _loc5_;
      }
   }
}

