package com.mxw.game.world.handlers
{
   import com.mxw.common.gameCommon.display.ITick;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   
   public class CustomHandler extends AbstractHandler
   {
      
      private var _aryTicks:Array = [];
      
      public function CustomHandler()
      {
         super();
      }
      
      public static function getInstance() : CustomHandler
      {
         return InstanceManager.createSingletonInstance(CustomHandler);
      }
      
      public function removeTick(param1:ITick) : void
      {
         var _loc2_:int = this._aryTicks.indexOf(param1);
         if(_loc2_ != -1)
         {
            this._aryTicks.splice(_loc2_,1);
         }
      }
      
      override public function tick(param1:int) : void
      {
         var _loc2_:ITick = null;
         for each(_loc2_ in this._aryTicks)
         {
            _loc2_.tick(param1);
         }
      }
      
      public function addTick(param1:ITick) : void
      {
         if(this._aryTicks.indexOf(param1) == -1)
         {
            this._aryTicks.push(param1);
         }
      }
   }
}

