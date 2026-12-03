package com.mxw.game
{
   import com.mxw.common.API;
   import com.mxw.common.data.skills.Job0;
   import com.mxw.common.gameCommon.KeyCode;
   import com.mxw.common.gameCommon.KeyDef;
   import com.mxw.common.gameCommon.KeyManager;
   import com.mxw.common.gameCommon.config.SysCfg;
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.game.client.DataCenter;
   import com.mxw.game.ui.UI;
   import com.mxw.game.world.World;
   import com.mxw.game.world.handlers.SkillHandler;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import flash.events.KeyboardEvent;
   import flash.ui.Keyboard;
   import flash.utils.Dictionary;
   
   public class GameKey
   {
      
      private static var PlayerKeyEnable:Boolean = true;
      
      private static var UIKeyEnable:Boolean = true;
      
      private static var keyEnableArr:Array = [0,0];
      
      public function GameKey()
      {
         super();
         this.initialize();
      }
      
      public static function getDefaultKeyData() : Dictionary
      {
         var _loc2_:Object = null;
         var _loc1_:Dictionary = new Dictionary();
         for each(_loc2_ in KeyDef.BASE_SHORTCUT_KEYS)
         {
            if(_loc2_.id != -1)
            {
               _loc1_[_loc2_.defaultKeyId] = {
                  "type":_loc2_.type,
                  "action":_loc2_.id,
                  "position":0
               };
            }
         }
         return _loc1_;
      }
      
      public static function getKeyCode(param1:int) : int
      {
         var _loc3_:Object = null;
         var _loc2_:int = 0;
         for each(_loc3_ in KeyDef.KEYBOARD_BTNS)
         {
            if(_loc3_.keyId == param1)
            {
               _loc2_ = int(_loc3_.keyCode);
               break;
            }
         }
         return _loc2_;
      }
      
      public static function getAtkKeyCode() : uint
      {
         var _loc2_:Object = null;
         var _loc1_:Dictionary = DataCenter.getInstance().keyMap;
         for(_loc2_ in _loc1_)
         {
            if(Boolean(_loc1_[_loc2_]) && Boolean(_loc1_[_loc2_].type == KeyDef.KEY_TYPE_ACTION) && _loc1_[_loc2_].action == KeyDef.KEY_ID_52)
            {
               return GameKey.getKeyCode(int(_loc2_));
            }
         }
         return 0;
      }
      
      public static function getInstance() : GameKey
      {
         return InstanceManager.createSingletonInstance(GameKey);
      }
      
      public function setKeyControl(param1:int, param2:int) : void
      {
         if(param1 > 0)
         {
            keyEnableArr[0] += 1;
         }
         if(param1 < 0)
         {
            keyEnableArr[0] = keyEnableArr[0] - 1;
         }
         if(param2 > 0)
         {
            keyEnableArr[1] += 1;
         }
         if(param2 < 0)
         {
            keyEnableArr[1] = keyEnableArr[1] - 1;
         }
         PlayerKeyEnable = keyEnableArr[0] > 0 ? false : true;
         UIKeyEnable = keyEnableArr[1] > 0 ? false : true;
         if(!this.canPlayerMove() && Boolean(API.player))
         {
         }
      }
      
      public function get playerKeyEnable() : Boolean
      {
         return PlayerKeyEnable;
      }
      
      public function canPlayerMove() : Boolean
      {
         return keyEnableArr[0] <= 0;
      }
      
      private function fireConsumeAction(param1:int) : void
      {
         UI.getInstance().onUseItemByShortCut(param1);
      }
      
      private function getKeyId(param1:int) : int
      {
         var _loc3_:Object = null;
         var _loc2_:int = 0;
         for each(_loc3_ in KeyDef.KEYBOARD_BTNS)
         {
            if(_loc3_.keyCode == param1)
            {
               _loc2_ = int(_loc3_.keyId);
               break;
            }
         }
         return _loc2_;
      }
      
      private function fireKeyBindingKeyUp(param1:Object) : void
      {
         var _loc2_:int = int(param1.type);
         var _loc3_:int = int(param1.action);
         switch(_loc2_)
         {
            case KeyDef.KEY_TYPE_UI:
               this.fireUIAction(_loc3_);
               break;
            case KeyDef.KEY_TYPE_SKILL:
               this.fireSkillActionKeyDown(_loc3_);
               break;
            case KeyDef.KEY_TYPE_CONSUME:
               this.fireConsumeAction(_loc3_);
         }
      }
      
      private function fireUIAction(param1:int) : void
      {
         if(!UIKeyEnable)
         {
            return;
         }
         var _loc2_:* = UI.getInstance().content;
         switch(param1)
         {
            case KeyDef.KEY_ID_2:
               _loc2_.menuPane.__showCharWindow();
               break;
            case KeyDef.KEY_ID_0:
               if(KuaFuManager.getInstance().inKuaFuBattle())
               {
                  return;
               }
               _loc2_.menuPane.__showItemFrame();
               break;
            case KeyDef.KEY_ID_1:
               _loc2_.menuPane.__showSkillFrame();
               break;
            case KeyDef.KEY_ID_23:
               _loc2_.menuPane.__showPetWindow();
               break;
            case KeyDef.KEY_ID_3:
               if(KuaFuManager.getInstance().inKuaFuBattle())
               {
                  return;
               }
               _loc2_.menuPane.__showQuestWindow();
               break;
            case KeyDef.KEY_ID_8:
               if(KuaFuManager.getInstance().inKuaFuBattle())
               {
                  return;
               }
               _loc2_.menuPane.__showTroopWindow();
               break;
            case KeyDef.KEY_ID_4:
               if(KuaFuManager.getInstance().inKuaFuBattle())
               {
                  return;
               }
               _loc2_.menuPane.__showFriendWindow();
               break;
            case KeyDef.KEY_ID_17:
               if(KuaFuManager.getInstance().inKuaFuBattle())
               {
                  return;
               }
               _loc2_.famillyManager.showMainWindow();
               break;
            case KeyDef.KEY_ID_22:
               if(KuaFuManager.getInstance().inKuaFuBattle())
               {
                  return;
               }
               _loc2_.setCashShopVisible();
               break;
            case KeyDef.KEY_ID_9:
               if(KuaFuManager.getInstance().inKuaFuBattle())
               {
                  return;
               }
               _loc2_.menuPane.__showKeyboardFrame();
               break;
            case KeyDef.KEY_ID_5:
               if(KuaFuManager.getInstance().inKuaFuBattle())
               {
                  return;
               }
               _loc2_.smallMapWindow.largeHandler(null);
               break;
            case KeyDef.KEY_ID_6:
               SysCfg.getInstance().hideCharAnimation = !SysCfg.getInstance().hideCharAnimation;
               break;
            case KeyDef.KEY_ID_7:
               SysCfg.getInstance().hideCharName = !SysCfg.getInstance().hideCharName;
               break;
            case KeyDef.KEY_ID_10:
               SysCfg.getInstance().forbidMapBackgoundMusic = !SysCfg.getInstance().forbidMapBackgoundMusic;
               SysCfg.getInstance().forbidActionVoice = !SysCfg.getInstance().forbidActionVoice;
               _loc2_.smallMapWindow.setVoiceBtnSelected(SysCfg.getInstance().forbidMapBackgoundMusic);
               break;
            case KeyDef.KEY_ID_12:
               if(KuaFuManager.getInstance().inKuaFuBattle())
               {
                  return;
               }
               _loc2_.menuPane.breathPane.__biGuanExp();
               break;
            case KeyDef.KEY_ID_13:
               if(KuaFuManager.getInstance().inKuaFuBattle())
               {
                  return;
               }
               _loc2_.reverseDisplay(UIConfig.GUA_JI_SETTING_WINDOW);
               break;
            case KeyDef.KEY_ID_14:
               if(KuaFuManager.getInstance().inKuaFuBattle())
               {
                  return;
               }
               _loc2_.reverseDisplay(UIConfig.RANK_WINDOW_2);
               break;
            case KeyDef.KEY_ID_15:
               if(KuaFuManager.getInstance().inKuaFuBattle())
               {
                  return;
               }
               _loc2_.setEfforDesignationWindowVisible();
               break;
            case KeyDef.KEY_ID_16:
               _loc2_.chatPane.onArrowBtnClick();
         }
      }
      
      private function onKeyDown(param1:KeyboardEvent) : void
      {
         if(World.getInstance().maploading)
         {
            return;
         }
         var _loc2_:int = int(param1.keyCode);
         var _loc3_:int = this.getKeyId(_loc2_);
         var _loc4_:Object = this.getCocoKeyBinding(_loc3_);
         if(!param1.ctrlKey)
         {
            if(_loc4_)
            {
               this.fireKeyBindingDown(_loc4_);
            }
         }
         else if(_loc2_ != Keyboard.CONTROL)
         {
            switch(_loc2_)
            {
               case KeyCode.KEY_Y:
                  SysCfg.getInstance().forbidActionVoice = !SysCfg.getInstance().forbidActionVoice;
                  break;
               case KeyCode.KEY_1:
               case KeyCode.KEY_2:
               case KeyCode.KEY_3:
               case KeyCode.KEY_4:
               case KeyCode.KEY_5:
                  API.ui.content.menuPane.shortcutColumnPane.savePetDefaultSkill(_loc2_);
                  break;
               case KeyCode.KEY_U:
                  SkillHandler.getInstance().fireSkillKeyDown(Job0.couple1);
            }
         }
      }
      
      public function get CONTROL_PICKUP() : int
      {
         var _loc1_:int = KeyDef.KEY_TYPE_ACTION;
         var _loc2_:int = 50;
         var _loc3_:int = this.getCocoKeyBindingIndex(_loc2_,_loc1_);
         return getKeyCode(_loc3_);
      }
      
      public function get uiKeyEnable() : Boolean
      {
         return UIKeyEnable;
      }
      
      private function initialize() : void
      {
         KeyManager.getInstance().addEventListener(KeyboardEvent.KEY_DOWN,this.onKeyDown);
         KeyManager.getInstance().addEventListener(KeyboardEvent.KEY_UP,this.onKeyUp);
      }
      
      private function getCocoKeyBinding(param1:int) : Object
      {
         var _loc2_:Object = null;
         var _loc3_:Dictionary = DataCenter.getInstance().keyMap;
         if(_loc3_)
         {
            _loc2_ = _loc3_[param1];
         }
         return _loc2_;
      }
      
      public function getDirKeyCode() : Object
      {
         var _loc3_:Object = null;
         var _loc1_:Object = {};
         var _loc2_:Dictionary = DataCenter.getInstance().keyMap;
         for(_loc3_ in _loc2_)
         {
            if(Boolean(_loc2_[_loc3_]) && Boolean(_loc2_[_loc3_].type == KeyDef.KEY_TYPE_DIRECTION) && _loc2_[_loc3_].action == KeyDef.KEY_ID_70)
            {
               _loc1_.up = GameKey.getKeyCode(int(_loc3_));
            }
            if(Boolean(_loc2_[_loc3_]) && Boolean(_loc2_[_loc3_].type == KeyDef.KEY_TYPE_DIRECTION) && _loc2_[_loc3_].action == KeyDef.KEY_ID_71)
            {
               _loc1_.down = GameKey.getKeyCode(int(_loc3_));
            }
            if(Boolean(_loc2_[_loc3_]) && Boolean(_loc2_[_loc3_].type == KeyDef.KEY_TYPE_DIRECTION) && _loc2_[_loc3_].action == KeyDef.KEY_ID_72)
            {
               _loc1_.left = GameKey.getKeyCode(int(_loc3_));
            }
            if(Boolean(_loc2_[_loc3_]) && Boolean(_loc2_[_loc3_].type == KeyDef.KEY_TYPE_DIRECTION) && _loc2_[_loc3_].action == KeyDef.KEY_ID_73)
            {
               _loc1_.right = GameKey.getKeyCode(int(_loc3_));
            }
         }
         return _loc1_;
      }
      
      private function getCocoKeyBindingIndex(param1:int, param2:int) : int
      {
         var _loc5_:Object = null;
         var _loc6_:* = undefined;
         var _loc3_:Dictionary = DataCenter.getInstance().keyMap;
         var _loc4_:int = -1;
         for(_loc6_ in _loc3_)
         {
            _loc5_ = _loc3_[_loc6_];
            if(_loc5_.action == param1 && _loc5_.type == param2)
            {
               _loc4_ = _loc6_;
               break;
            }
         }
         return _loc4_;
      }
      
      private function fireSkillActionKeyDown(param1:int) : void
      {
         SkillHandler.getInstance().fireSkillKeyDown(param1);
      }
      
      private function fireCharacterAction(param1:int) : void
      {
         if(!PlayerKeyEnable)
         {
            return;
         }
         switch(param1)
         {
            case 51:
               SkillHandler.getInstance().switchTarget();
               break;
            case 52:
               SkillHandler.getInstance().fireSkillKeyDown(0);
               break;
            case KeyDef.KEY_ID_54:
               if(KuaFuManager.getInstance().inKuaFuBattle())
               {
                  return;
               }
               API.healHandler.triggerHealState();
               break;
            case KeyDef.KEY_ID_55:
               if(KuaFuManager.getInstance().inKuaFuBattle())
               {
                  return;
               }
               API.guajiHandler.isStart = !API.guajiHandler.isStart;
               break;
            case KeyDef.KEY_ID_56:
               API.petHandler.fuShenOrHuiShouPet();
               break;
            case KeyDef.KEY_ID_57:
               API.world.bgFlagHandler.shortcutGotoPickFlag();
         }
      }
      
      private function onKeyUp(param1:KeyboardEvent) : void
      {
         if(World.getInstance().maploading)
         {
            return;
         }
         var _loc2_:int = int(param1.keyCode);
         var _loc3_:int = this.getKeyId(_loc2_);
         var _loc4_:Object = this.getCocoKeyBinding(_loc3_);
         if(!param1.ctrlKey)
         {
            if(_loc4_)
            {
               this.fireKeyBindingKeyUp(_loc4_);
            }
         }
      }
      
      public function set uiKeyEnable(param1:Boolean) : void
      {
         UIKeyEnable = param1;
      }
      
      private function fireKeyBindingDown(param1:Object) : void
      {
         var _loc2_:int = int(param1.type);
         var _loc3_:int = int(param1.action);
         switch(_loc2_)
         {
            case KeyDef.KEY_TYPE_ACTION:
               this.fireCharacterAction(_loc3_);
         }
      }
      
      public function get CONTROL_JUMP() : int
      {
         var _loc1_:int = KeyDef.KEY_TYPE_ACTION;
         var _loc2_:int = 53;
         var _loc3_:int = this.getCocoKeyBindingIndex(_loc2_,_loc1_);
         return getKeyCode(_loc3_);
      }
   }
}

