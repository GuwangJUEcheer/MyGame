package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.config.Config;
   import com.mxw.common.gameCommon.utils.Util;
   import com.mxw.common.tools.ItemType;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.controls.tips.MToolTipDefault;
   import com.mxw.uifl.base.controls.tips.MToolTipKunChong;
   import com.mxw.uifl.base.controls.tips.MToolTipLingQiTip;
   import com.mxw.uifl.base.controls.tips.MToolTipRenJuTip;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.controls.tips.MToolTipZhuangBei;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.controls.yiZhi.YiZhiData;
   import com.mxw.uifl.controls.yiZhi.YiZhiTip;
   import flash.display.Sprite;
   
   public class ItemInfoWindow extends MWindow
   {
      
      public function ItemInfoWindow()
      {
         super();
         mouseChildren = mouseEnabled = false;
      }
      
      public function setURLTip(param1:String) : void
      {
         var _loc2_:MToolTipText = null;
         var _loc3_:int = 0;
         if(param1 != null && param1 != "")
         {
            _loc2_ = MToolTipText.createToolTip(PopUpMananger.stage,this,param1);
            _loc2_.text = param1;
            addChild(_loc2_);
            x = PopUpMananger.stage.mouseX + 10;
            y = PopUpMananger.stage.mouseY - _loc2_.height;
            _loc3_ = Config.STAGE_WIDTH - _loc2_.width;
            x = x > _loc3_ ? _loc3_ : x;
            y = y < 0 ? 0 : y;
         }
      }
      
      public function setYizhiItemTip(param1:int) : void
      {
         var _loc2_:YiZhiTip = null;
         var _loc3_:int = 0;
         if(param1 != 0)
         {
            _loc2_ = YiZhiTip.createToolTip(PopUpMananger.stage,this,YiZhiData.getYiZhiData(param1));
            _loc2_.drawNow();
            addChild(_loc2_);
            x = PopUpMananger.stage.mouseX + 10;
            y = PopUpMananger.stage.mouseY - _loc2_.height;
            _loc3_ = Config.STAGE_WIDTH - _loc2_.width;
            x = x > _loc3_ ? _loc3_ : x;
            y = y < 0 ? 0 : y;
         }
      }
      
      public function setValue(param1:Object) : void
      {
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:RegExp = null;
         var _loc5_:Sprite = null;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:Object = null;
         if(param1)
         {
            _loc2_ = Util.deepCloneObject(param1);
            _loc3_ = ItemFactory.createSingleItem(_loc2_.id);
            _loc2_.baseInfo = _loc3_.baseInfo;
            _loc4_ = /\((\d)\)/gim;
            _loc2_.name = _loc2_.name.replace("【","");
            _loc2_.name = _loc2_.name.replace("】","");
            _loc2_.name = _loc2_.name.replace(_loc4_,"");
            _loc6_ = ItemType.getTypeFromId(_loc2_.id);
            if(_loc6_ == ItemType.ZhuangBeiPlayer || _loc6_ == ItemType.ZhuangBeiPet)
            {
               _loc8_ = API.dataCenter.getEquipedItemById(_loc2_.id);
               if(ItemType.isItemAKunChong(_loc2_.id))
               {
                  _loc5_ = MToolTipKunChong.createKunChongTipSprite(_loc2_);
               }
               else
               {
                  _loc5_ = MToolTipZhuangBei.createEqpTip(_loc2_,_loc8_);
               }
            }
            else if(_loc6_ == ItemType.LIngQi)
            {
               _loc5_ = MToolTipLingQiTip.createLingQiTip(_loc2_,_loc8_);
            }
            else if(_loc6_ == ItemType.RenJu)
            {
               _loc5_ = MToolTipRenJuTip.createRenJuTip(_loc2_,_loc8_);
            }
            else
            {
               _loc5_ = MToolTipDefault.createDefaultTip(_loc2_);
            }
            addChild(_loc5_);
            x = PopUpMananger.stage.mouseX + 10;
            y = PopUpMananger.stage.mouseY - _loc5_.height;
            _loc7_ = Config.STAGE_WIDTH - _loc5_.width;
            x = x > _loc7_ ? _loc7_ : x;
            y = y < 0 ? 0 : y;
         }
      }
   }
}

