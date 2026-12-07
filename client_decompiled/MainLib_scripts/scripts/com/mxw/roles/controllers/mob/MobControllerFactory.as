package com.mxw.roles.controllers.mob
{
   import com.mxw.roles.Monster;
   import com.mxw.roles.ai.MonsterBaseControllers;
   import com.mxw.roles.ai.MouseAIController;
   import com.mxw.roles.ai.ProtectMonsterAIController;
   import com.mxw.roles.ai.TowerFightingAIController;
   import com.mxw.roles.controllers.AbstractController;
   
   public class MobControllerFactory
   {
      
      public function MobControllerFactory()
      {
         super();
      }
      
      public static function getController(param1:int, param2:Monster) : AbstractController
      {
         var _loc3_:int = param1;
         if(Boolean(param2.spawnInfo.tdPaths) && param2.spawnInfo.tdPaths.length > 0)
         {
            return new TowerFightingAIController();
         }
         switch(_loc3_)
         {
            case 1:
               return new MouseAIController();
            case 2:
               return new ProtectMonsterAIController();
            default:
               return new MonsterBaseControllers();
         }
      }
   }
}

