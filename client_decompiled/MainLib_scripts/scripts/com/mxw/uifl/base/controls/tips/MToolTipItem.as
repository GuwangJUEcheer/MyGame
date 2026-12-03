package com.mxw.uifl.base.controls.tips
{
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.HunjieData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.data.items.LingQiData;
   import com.mxw.common.data.items.RenJuData;
   import com.mxw.common.data.items.ShenqiData;
   import com.mxw.common.tools.ItemType;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.events.UIMainEvent;
   import flash.display.DisplayObjectContainer;
   import flash.events.MouseEvent;
   
   public class MToolTipItem extends MToolTip
   {
      
      protected static const MAX_WIDTH:int = 280;
      
      protected static const KEYIN_ICON_WIDTH:int = 240;
      
      protected static const KEYIN_ICON_HEIGHT:int = 120;
      
      protected static const RATIO:int = 5;
      
      private var _equipedItem:Object;
      
      public function MToolTipItem()
      {
         super();
      }
      
      public static function getBaseAttrName(param1:int) : String
      {
         return ItemFactory.SUB_ATTR_TYPE_NAMES[ItemFactory.SUB_ATTR_TYPES.indexOf(param1)];
      }
      
      public static function createToolTip(param1:DisplayObjectContainer = null, param2:* = null, param3:Object = null, param4:Object = null) : MToolTipItem
      {
         var _loc5_:MToolTipItem = new MToolTipItem();
         _loc5_._equipedItem = param4;
         _loc5_.showToolTip(param1,param2,param3);
         return _loc5_;
      }
      
      public static function getKeYinStr(param1:int) : String
      {
         return ItemFactory.SUB_ATTR_TYPE_NAMES[ItemFactory.SUB_ATTR_TYPES.indexOf(param1)];
      }
      
      public static function createShenqiToolTip(param1:DisplayObjectContainer = null, param2:* = null, param3:Object = null, param4:Object = null) : MToolTipItem
      {
         var _loc5_:MToolTipItem = new MToolTipItem();
         _loc5_.showToolTip(param1,param2,param3);
         return _loc5_;
      }
      
      public static function setTextColor(param1:String, param2:uint) : String
      {
         return "<font color=\"#" + param2.toString(16) + "\">" + param1 + "</font>";
      }
      
      public static function getKeYinNameStr(param1:String) : String
      {
         return ItemFactory.SUB_ATTR_TYPE_NAMES[ItemFactory.SUB_ATTR_TYPE_EN_NAMES.indexOf(param1)];
      }
      
      public static function getBaseAttrStr(param1:int) : String
      {
         return ItemFactory.SUB_ATTR_TYPE_EN_NAMES[ItemFactory.SUB_ATTR_TYPES.indexOf(param1)];
      }
      
      override protected function setValue() : void
      {
         if(_value)
         {
            if(_value is EqpData)
            {
               if(int(String(_value.id).substr(0,3)) == ItemType.KunChong)
               {
                  addChild(MToolTipKunChong.createKunChongTip(_value,this._equipedItem));
               }
               else
               {
                  addChild(MToolTipZhuangBei.createEqpTip(_value,this._equipedItem));
               }
            }
            else if(_value is ShenqiData)
            {
               addChild(MToolTipShenQiTip.createShenQiTip(_value,this._equipedItem));
            }
            else if(_value is HunjieData)
            {
               addChild(MToolTipHunJie.createHunJieTip(_value,this._equipedItem));
            }
            else if(_value is LingQiData)
            {
               addChild(MToolTipLingQiTip.createLingQiTip(_value,this._equipedItem));
            }
            else if(_value is RenJuData)
            {
               addChild(MToolTipRenJuTip.createRenJuTip(_value,this._equipedItem));
            }
            else
            {
               addChild(MToolTipDefault.createDefaultTip(_value));
            }
         }
      }
      
      override protected function __onMouseRollOver(param1:MouseEvent) : void
      {
         var _loc2_:UIMainEvent = new UIMainEvent(UIMainEvent.UI_REMOVE_ITEM_INFO_WINDOW);
         UIMainEvent.dispatcher.dispatchEvent(_loc2_);
         super.__onMouseRollOver(param1);
      }
   }
}

