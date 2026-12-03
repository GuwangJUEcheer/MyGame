package com.mxw.game.world.handlers
{
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.map.Map;
   import com.mxw.map.data.MapTip;
   import com.mxw.map.renders.MapTipRender;
   
   public class MapTipHandler
   {
      
      protected var _hitTip:MapTip;
      
      public function MapTipHandler()
      {
         super();
      }
      
      public static function getInstance() : MapTipHandler
      {
         return InstanceManager.createSingletonInstance(MapTipHandler);
      }
      
      public function set hitTip(param1:MapTip) : void
      {
         var _loc2_:MapTipRender = null;
         if(this._hitTip != param1)
         {
            if(param1)
            {
               _loc2_ = Map.getInstance().mapRender.tipRenders[param1.index] as MapTipRender;
               _loc2_.showTip();
            }
            else
            {
               _loc2_ = Map.getInstance().mapRender.tipRenders[this._hitTip.index] as MapTipRender;
               _loc2_.hideTip();
            }
            this._hitTip = param1;
         }
      }
   }
}

