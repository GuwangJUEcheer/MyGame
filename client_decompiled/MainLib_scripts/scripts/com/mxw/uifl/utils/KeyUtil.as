package com.mxw.uifl.utils
{
   import com.mxw.common.gameCommon.KeyDef;
   import com.mxw.uifl.base.managers.DragManager;
   import flash.utils.Dictionary;
   
   public class KeyUtil
   {
      
      public function KeyUtil()
      {
         super();
      }
      
      public static function getKeyboardDic() : Dictionary
      {
         var _loc1_:Dictionary = new Dictionary();
         var _loc2_:int = int(KeyDef.KEYBOARD_TEXTS.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc1_[KeyDef.KEYBOARD_TEXTS[_loc3_]] = KeyDef.KEYBOARD_BTNS[_loc3_];
            _loc3_++;
         }
         return _loc1_;
      }
      
      public static function getKeyData(param1:Object, param2:String) : Object
      {
         var _loc3_:Object = null;
         if(param2 == DragManager.ITEM_WINDOW)
         {
            _loc3_ = {
               "type":KeyDef.KEY_TYPE_CONSUME,
               "action":param1.id
            };
         }
         else if(param2 == DragManager.SKILL_WINDOW)
         {
            _loc3_ = {
               "type":KeyDef.KEY_TYPE_SKILL,
               "action":param1.id
            };
         }
         else if(param2 == DragManager.KEYBOARD_CELL)
         {
            _loc3_ = {
               "type":param1.type,
               "action":param1.action
            };
         }
         else if(param2 == DragManager.KEYBOARD_BASE_LIST)
         {
            _loc3_ = {
               "type":param1.type,
               "action":param1.id
            };
         }
         else if(DragManager.CONSORTCELLPANE)
         {
            _loc3_ = {
               "type":KeyDef.KEY_TYPE_SKILL,
               "action":param1.id
            };
         }
         return _loc3_;
      }
      
      public static function getBaseKeyByPosition(param1:int) : Object
      {
         var _loc2_:Object = null;
         for each(_loc2_ in KeyDef.BASE_SHORTCUT_KEYS)
         {
            if(_loc2_.position == param1)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      public static function getKeyboardCellValue(param1:int) : Object
      {
         var _loc2_:Object = null;
         for each(_loc2_ in KeyDef.KEYBOARD_BTNS)
         {
            if(param1 == _loc2_.keyId)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      public static function getPositionOfBaseKeys(param1:int, param2:int) : int
      {
         var _loc3_:Object = null;
         for each(_loc3_ in KeyDef.BASE_SHORTCUT_KEYS)
         {
            if(_loc3_.type == param1 && _loc3_.id == param2)
            {
               return _loc3_.position;
            }
         }
         return -1;
      }
      
      public static function getShortcutKeyName(param1:int) : String
      {
         var _loc2_:Object = null;
         for each(_loc2_ in KeyDef.BASE_SHORTCUT_KEYS)
         {
            if(_loc2_.id == param1)
            {
               return _loc2_.name;
            }
         }
         return "";
      }
   }
}

