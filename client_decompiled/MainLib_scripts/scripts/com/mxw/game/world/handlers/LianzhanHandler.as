package com.mxw.game.world.handlers
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.PicTool;
   import com.mxw.game.ui.UI;
   import com.mxw.roles.Character;
   import flash.display.DisplayObject;
   
   public class LianzhanHandler
   {
      
      public static const STAGE1:int = 9000001;
      
      public static const STAGE2:int = 9000002;
      
      public static const STAGE3:int = 9000003;
      
      public static const STAGE4:int = 9000004;
      
      public static const STAGE5:int = 9000005;
      
      public static const STAGE6:int = 9000006;
      
      public static const STAGE7:int = 9000007;
      
      public static const STAGE8:int = 9000008;
      
      private var buffs:Object = new Object();
      
      public var count:int = 0;
      
      public function LianzhanHandler()
      {
         super();
      }
      
      public static function getInstance() : LianzhanHandler
      {
         return InstanceManager.createSingletonInstance(LianzhanHandler);
      }
      
      public function applyBuff(param1:int, param2:int, param3:int) : void
      {
         this.removeBuff();
         var _loc4_:int = 9000000 + param1;
         var _loc5_:Object = ImgUtil.getImg(ImgType.Buff,"Lianzhan");
         _loc5_ = ObjectAccessor.getFromObject(_loc5_,param1 * 100 + "");
         var _loc6_:String = ObjectAccessor.getFromObject(_loc5_,"buffName") || "";
         var _loc7_:String = ObjectAccessor.getFromObject(_loc5_,"buffDesc") || "";
         var _loc8_:DisplayObject = PicTool.getSkillPic(_loc4_);
         var _loc9_:Object = {
            "skillId":_loc4_,
            "name":_loc6_,
            "remainTime":param2,
            "totalTime":param3,
            "desc":_loc7_,
            "icon":_loc8_
         };
         this.buffs[_loc4_] = 1;
         UI.getInstance().content.buffPanel.addBuff(_loc9_);
      }
      
      public function removeBuff() : void
      {
         var _loc1_:String = null;
         for(_loc1_ in this.buffs)
         {
            UI.getInstance().content.buffPanel.removeBuff(parseInt(_loc1_));
            delete this.buffs[_loc1_];
         }
      }
      
      public function onLianzhanStage(param1:int, param2:int, param3:int, param4:int, param5:int) : void
      {
         var _loc6_:Character = null;
         if(param5 == API.dataCenter.playerId)
         {
            if(param1 == 0)
            {
               this.removeBuff();
            }
            else
            {
               this.applyBuff(param1,param3,param4);
            }
            API.player.setLianzhanEffect(param1);
         }
         else
         {
            _loc6_ = API.characterHandler.getCharacter(param5);
            if(_loc6_)
            {
               _loc6_.setLianzhanEffect(param1);
            }
         }
      }
   }
}

