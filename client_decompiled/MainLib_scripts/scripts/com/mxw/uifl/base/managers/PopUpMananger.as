package com.mxw.uifl.base.managers
{
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.ui.UIConfig;
   import flash.display.DisplayObject;
   import flash.display.Graphics;
   import flash.display.Sprite;
   import flash.display.Stage;
   import flash.events.MouseEvent;
   
   public class PopUpMananger
   {
      
      public static var uiMain:*;
      
      private static var maskView:Sprite;
      
      public static var stage:Stage;
      
      private static var _bgAlpha:Number;
      
      private static var _windows:Array = [];
      
      private static var _bgColor:uint = 0;
      
      public function PopUpMananger()
      {
         super();
      }
      
      public static function resize() : void
      {
         var _loc3_:DisplayObject = null;
         var _loc4_:DisplayObject = null;
         var _loc5_:Graphics = null;
         var _loc1_:int = int(_windows.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = _windows[_loc2_][0] as DisplayObject;
            _loc4_ = _windows[_loc2_][1] as DisplayObject;
            positionWindwo(_loc3_,_loc4_);
            if(_loc3_.parent)
            {
               if(_loc3_.parent != uiMain)
               {
                  _loc5_ = Sprite(_loc3_.parent).graphics;
                  _loc5_.clear();
                  _loc5_.beginFill(_bgColor,_bgAlpha);
                  _loc5_.drawRect(0,0,Config.STAGE_WIDTH,Config.STAGE_HEIGHT);
                  _loc5_.endFill();
               }
            }
            _loc2_++;
         }
      }
      
      public static function centerWindow(param1:DisplayObject, param2:Boolean = false, param3:DisplayObject = null, param4:Number = 0.3, param5:uint = 0) : void
      {
         if(!param1 || !uiMain)
         {
            return;
         }
         _bgAlpha = param4;
         _bgColor = param5;
         var _loc6_:Array = [];
         _loc6_.push(param1);
         _loc6_.push(param3);
         _windows.push(_loc6_);
         positionWindwo(param1,param3);
         showWindow(param1,param2,param3);
      }
      
      public static function showWindow(param1:DisplayObject, param2:Boolean = false, param3:DisplayObject = null) : void
      {
         var _loc4_:Sprite = null;
         var _loc5_:Graphics = null;
         var _loc6_:int = 0;
         if(!uiMain || !param1)
         {
            return;
         }
         if(param2)
         {
            _loc4_ = new Sprite();
            _loc4_.addEventListener(MouseEvent.MOUSE_UP,onMaskView);
            _loc5_ = _loc4_.graphics;
            _loc5_.clear();
            _loc5_.beginFill(_bgColor,_bgAlpha);
            _loc5_.drawRect(0,0,Config.STAGE_WIDTH,Config.STAGE_HEIGHT);
            _loc5_.endFill();
            if(param3)
            {
               _loc4_.addChild(param3);
               _loc4_.addChild(param1);
            }
            else
            {
               _loc4_.addChild(param1);
            }
            if(Boolean(uiMain.messageTipContainer) && Boolean(uiMain.contains(uiMain.messageTipContainer)))
            {
               _loc6_ = int(uiMain.getChildIndex(uiMain.messageTipContainer));
               uiMain.addChildAt(_loc4_,_loc6_);
            }
            else
            {
               uiMain.addChild(_loc4_);
            }
         }
         else if(Boolean(uiMain.scrolledAnnouncePane) && Boolean(uiMain.contains(uiMain.scrolledAnnouncePane)))
         {
            _loc6_ = int(uiMain.getChildIndex(uiMain.scrolledAnnouncePane));
            uiMain.addChildAt(param1,_loc6_);
         }
         else
         {
            uiMain.addChild(param1);
         }
      }
      
      private static function positionWindwo(param1:DisplayObject, param2:DisplayObject = null) : void
      {
         var _loc3_:int = 0;
         if(param2)
         {
            param1.x = (Config.STAGE_WIDTH - param1.width - param2.width) / 2;
            param2.x = param1.x + param1.width + 5;
            if(param1.hasOwnProperty("background") && param2.hasOwnProperty("background"))
            {
               _loc3_ = Math.max(param1["background"].height,param2["background"].height);
            }
            else
            {
               _loc3_ = Math.max(param1.height,param2.height);
            }
            param2.y = param1.y = Math.round(Config.STAGE_HEIGHT - _loc3_ >> 1);
         }
         else
         {
            param1.x = Math.round(Config.STAGE_WIDTH - param1.width >> 1);
            param1.y = Math.round(Config.STAGE_HEIGHT - param1.height >> 1);
         }
      }
      
      private static function onMaskView(param1:MouseEvent) : void
      {
         var _loc2_:DragManager = DragManager.getInstance();
         if(_loc2_.dragData != null && !UIConfig.isEnableMove)
         {
            _loc2_.removeDragDataProxy();
         }
      }
      
      public static function removeWindow(param1:DisplayObject, param2:DisplayObject = null) : void
      {
         if(!param1)
         {
            return;
         }
         var _loc3_:int = int(_windows.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            if(_windows[_loc4_][0] == param1)
            {
               _windows.splice(_loc4_,1);
               break;
            }
            _loc4_++;
         }
         if(param1.parent)
         {
            if(param1.parent != uiMain)
            {
               uiMain.removeChild(param1.parent);
            }
            param1.parent.removeChild(param1);
            param1 = null;
         }
         if(!param2)
         {
            return;
         }
         if(param2.parent)
         {
            param2.parent.removeChild(param2);
         }
      }
   }
}

