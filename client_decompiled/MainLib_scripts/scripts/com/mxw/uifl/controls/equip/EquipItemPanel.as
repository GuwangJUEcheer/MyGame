package com.mxw.uifl.controls.equip
{
   import com.mxw.common.tools.LangUtil;
   import com.mxw.data.enums.EquipAptitudeType;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.data.item.CocoEquip;
   import flash.events.Event;
   
   public class EquipItemPanel extends ItemPanel
   {
      
      private var _showTransformCardTab:Boolean = false;
      
      public function EquipItemPanel()
      {
         super();
      }
      
      private function getItemByAppitude(param1:int) : Array
      {
         var _loc5_:CocoEquip = null;
         var _loc2_:int = _items ? int(_items.length) : 0;
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc5_ = _items[_loc4_];
            if(_loc5_.aptitude == param1)
            {
               _loc3_.push(_loc5_);
            }
            _loc4_++;
         }
         return _loc3_;
      }
      
      private function getTransformCards() : Array
      {
         var _loc4_:CocoEquip = null;
         var _loc6_:int = 0;
         var _loc1_:int = _items ? int(_items.length) : 0;
         var _loc2_:Array = [];
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_)
         {
            _loc4_ = _items[_loc3_];
            _loc6_ = EquipmentPosition.getItemEquipPosition(_loc4_.itemId);
            if(_loc6_ == EquipmentPosition.EquipSZ || _loc6_ == EquipmentPosition.PetE)
            {
               _loc2_.push(_loc4_);
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      override protected function setTabName() : void
      {
         var _loc1_:Array = LangUtil.get("ZHUANGBEIWANFA_QIANGHUA_TAB_NAMES").split("%");
         if(this._showTransformCardTab)
         {
            _loc1_.push("变身卡");
            _tabBar.buttonSize = [42,42,42,42,42,56];
         }
         else
         {
            _tabBar.buttonSize = [48];
         }
         _tabBar.dataProvider = _loc1_;
         _tabBar.selectedIndex = 0;
      }
      
      override protected function onTabChanged(param1:Event) : void
      {
         switch(_tabBar.selectedIndex)
         {
            case 0:
               _currentItems = _items;
               break;
            case 1:
               _currentItems = this.getItemByAppitude(EquipAptitudeType.WHITE);
               break;
            case 2:
               _currentItems = this.getItemByAppitude(EquipAptitudeType.BLUE);
               break;
            case 3:
               _currentItems = this.getItemByAppitude(EquipAptitudeType.GREEN);
               break;
            case 4:
               _currentItems = this.getItemByAppitude(EquipAptitudeType.PURPLE);
               break;
            case 5:
               _currentItems = this.getTransformCards();
         }
         super.onTabChanged(param1);
      }
      
      public function set showTransformCardTab(param1:Boolean) : void
      {
         this._showTransformCardTab = param1;
         if(this._tabBar)
         {
            this.setTabName();
            this.onTabChanged(null);
         }
      }
   }
}

