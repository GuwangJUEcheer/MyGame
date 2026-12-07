package com.mxw.uifl.controls.menu
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.KeyDef;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.managers.EventManager;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.kuafu.KuaFuManager;
   import com.mxw.uifl.events.BiGuanWindowEvent;
   import com.mxw.uifl.utils.KeyUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.utils.Dictionary;
   
   public class BreathPane extends Sprite
   {
      
      public var breathContainer:Sprite;
      
      public var petBtn:MButton3;
      
      public var biGuanExpBtn:MButton3;
      
      private var toolTip:MToolTipText;
      
      public var guaJiBtn:MButton3;
      
      public var breathMask:Sprite;
      
      public var breath_background:Sprite;
      
      public var practiseBtn:MButton3;
      
      private var toolTipDic:Dictionary;
      
      public function BreathPane()
      {
         super();
         this.breathContainer.mouseChildren = this.breathContainer.mouseEnabled = this.breathMask.mouseChildren = this.breathMask.mouseEnabled = false;
         this.toolTip = MToolTipText.createToolTip(stage,this.breath_background,CN.replaceString(CN.MENU_JINGHUA_TIP,0));
         this.practiseBtn.addEventListener(MouseEvent.CLICK,this.__practise,false,0,true);
         this.petBtn.addEventListener(MouseEvent.CLICK,this.__pet,false,0,true);
         this.biGuanExpBtn.addEventListener(MouseEvent.CLICK,this.__biGuanExp,false,0,true);
         this.guaJiBtn.addEventListener(MouseEvent.CLICK,this.__guaJi,false,0,true);
         this.toolTipDic = new Dictionary();
         var _loc1_:Array = [this.practiseBtn,this.petBtn,this.biGuanExpBtn,this.guaJiBtn];
         var _loc2_:int = int(_loc1_.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            this.toolTipDic[KeyDef.MENU_PRACTISE_SHORTCUT_KEYS[_loc3_]] = MToolTipText.createToolTip(PopUpMananger.stage,_loc1_[_loc3_],CN.MENU_PRACTISE_BTN_TIP_TEXT[_loc3_] + "，" + CN.KEYBOARD_SHORTCUT_KEY);
            _loc1_[_loc3_].addEventListener(MouseEvent.MOUSE_OVER,this.__onBtnMouseOver,false,0,true);
            _loc3_++;
         }
      }
      
      private function __practise(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.healHandler.triggerHealState();
      }
      
      public function __biGuanExp(param1:MouseEvent = null) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.ui.content.showLingquPane();
         var _loc2_:BiGuanWindowEvent = new BiGuanWindowEvent(BiGuanWindowEvent.BIGUAN_GAIN);
         EventManager.dispatchEvent(_loc2_);
      }
      
      private function __onBtnMouseOut(param1:MouseEvent) : void
      {
         MButton3(param1.currentTarget).filters = null;
         param1.currentTarget.removeEventListener(MouseEvent.MOUSE_OUT,this.__onBtnMouseOut);
      }
      
      public function setToolTip(param1:Dictionary) : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         for(_loc2_ in param1)
         {
            if(_loc2_ != 0 && Boolean(param1[_loc2_]))
            {
               _loc3_ = KeyDef.MENU_PRACTISE_SHORTCUT_KEYS.indexOf(param1[_loc2_].action);
               if(_loc3_ != -1 && Boolean(param1[_loc2_]))
               {
                  this.toolTipDic[param1[_loc2_].action].text = CN.MENU_PRACTISE_BTN_TIP_TEXT[_loc3_] + "，" + CN.KEYBOARD_SHORTCUT_KEY.substr(0,4) + "<font color=\"#00ff00\">" + KeyUtil.getKeyboardCellValue(int(_loc2_)).name + "</font>";
               }
            }
         }
      }
      
      private function __guaJi(param1:MouseEvent) : void
      {
         if(KuaFuManager.getInstance().inKuaFuBattle())
         {
            return;
         }
         API.guajiHandler.isStart = !API.guajiHandler.isStart;
      }
      
      public function setData(param1:int) : void
      {
         var _loc2_:Number = UIConfig.ZQ_MAX != 0 ? param1 / UIConfig.ZQ_MAX : 0;
         this.breathMask.y = 80 - int(this.breathMask.height * _loc2_);
         this.toolTip.text = CN.replaceString(CN.MENU_JINGHUA_TIP,param1,UIConfig.ZQ_MAX,UIConfig.ZQ_MAX);
      }
      
      private function __onBtnMouseOver(param1:MouseEvent) : void
      {
         MButton3(param1.currentTarget).filters = BaseUtil.getGlowFilter(16777215,5,5);
         param1.currentTarget.addEventListener(MouseEvent.MOUSE_OUT,this.__onBtnMouseOut,false,0,true);
      }
      
      private function __pet(param1:MouseEvent) : void
      {
         API.petHandler.fuShenOrHuiShouPet();
      }
   }
}

