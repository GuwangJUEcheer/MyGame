package com.mxw.game.world.handlers
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.game.world.World;
   import com.mxw.roles.Character;
   import com.mxw.roles.enums.MovementAction;
   
   public class PathPindingGuajiHandler
   {
      
      protected var toMobId:int = 0;
      
      protected var player:Character;
      
      protected var standingTime:int = 0;
      
      protected var charHandler:CharacterHandler;
      
      public var _type:int;
      
      protected var toMapId:int = 0;
      
      protected var guajiHandler:GuajiHandler;
      
      public function PathPindingGuajiHandler()
      {
         super();
      }
      
      public static function getInstance() : PathPindingGuajiHandler
      {
         return InstanceManager.createSingletonInstance(PathPindingGuajiHandler);
      }
      
      public function pathFindToMap(param1:int) : void
      {
         this.toMapId = param1;
         this.toMobId = 0;
         this.guajiHandler = GuajiHandler.getInstance();
         this.guajiHandler.isStart = false;
         this.player = World.getInstance().player;
         this.player.stopPathFind();
         this.charHandler = CharacterHandler.getInstance();
         this.charHandler.MovePlayerToMap(param1);
         this._type = 1;
         this.standingTime = 0;
      }
      
      public function stop() : void
      {
         if(this.type != 0)
         {
            if(this.guajiHandler.isStart)
            {
               this.guajiHandler.isStart = false;
            }
            else if(this.player.isPathFinding())
            {
               this.player.stopPathFind();
            }
            this._type = 0;
         }
      }
      
      public function pathFindToMob(param1:int, param2:int) : void
      {
         this.toMapId = param1;
         this.toMobId = param2;
         this.guajiHandler = GuajiHandler.getInstance();
         this.guajiHandler.isStart = false;
         this.player = World.getInstance().player;
         this.player.stopPathFind();
         this.charHandler = CharacterHandler.getInstance();
         this.charHandler.MovePlayerToMob(param1,param2);
         this._type = 2;
         this.standingTime = 0;
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      public function tick(param1:int) : void
      {
         if(this.type != 0)
         {
            if(!this.player.isPathFinding())
            {
               if(this.player.movementAction == MovementAction.STAND)
               {
                  if(this.standingTime < 1000)
                  {
                     this.standingTime += param1;
                  }
                  else
                  {
                     if(API.map.data.id == this.toMapId)
                     {
                        this.guajiHandler.isStart = true;
                        this._type = 0;
                     }
                     else if(this._type == 1)
                     {
                        this.pathFindToMap(this.toMapId);
                     }
                     else
                     {
                        this.pathFindToMob(this.toMapId,this.toMobId);
                     }
                     this.standingTime = 0;
                  }
               }
               else
               {
                  this.standingTime = 0;
               }
            }
         }
      }
   }
}

