package com.mxw.roles.controllers
{
   import p.logging.ILogger;
   import p.logging.Log;
   
   public class MobCommandController extends CommandController
   {
      
      private var _logger:ILogger = Log.getLogger("CommandController");
      
      public function MobCommandController()
      {
         super();
      }
      
      override public function addMovements(param1:Array) : void
      {
         this._movements = [];
         this._lastTime = 0;
         this._remainingTime = 0;
         super.addMovements(param1);
      }
      
      override public function tick(param1:int) : void
      {
         super.tick(param1);
      }
   }
}

