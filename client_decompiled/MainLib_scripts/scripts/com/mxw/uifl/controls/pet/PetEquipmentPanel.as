package com.mxw.uifl.controls.pet
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.data.item.CocoPet;
   import com.mxw.roles.avatar.PetSprite;
   import com.mxw.roles.data.PetAddValue;
   import com.mxw.roles.enums.ActionPet;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   
   public class PetEquipmentPanel extends MUIComponent
   {
      
      public static const LARGE:String = "large";
      
      public static const SMALL:String = "small";
      
      public var equip1:SimpleItemCell;
      
      public var equip3:SimpleItemCell;
      
      public var equip5:SimpleItemCell;
      
      public var equip2:SimpleItemCell;
      
      public var equip4:SimpleItemCell;
      
      private var _viewType:String;
      
      private var _petMovie:PetSprite;
      
      public var barMengHuan:MBar;
      
      public function PetEquipmentPanel(param1:String = "large")
      {
         super();
         this._viewType = param1;
         if(this._viewType == LARGE)
         {
            setSize(247,147);
         }
         else if(this._viewType == SMALL)
         {
            setSize(236,115);
         }
         setSkin(PetPic_background);
      }
      
      public function setPetData(param1:CocoPet) : void
      {
         var _loc5_:ItemData = null;
         if(!param1)
         {
            return;
         }
         this.equip1.itemData = null;
         this.equip2.itemData = null;
         this.equip3.itemData = null;
         this.equip4.itemData = null;
         this.equip5.itemData = null;
         var _loc2_:int = param1.equips ? int(param1.equips.length) : 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc5_ = ItemFactory.IItem2ItemData(param1.equips[_loc3_]);
            this.getEquipByPosition(_loc5_.position).itemData = _loc5_;
            _loc3_++;
         }
         var _loc4_:PetAddValue = new PetAddValue(param1);
         this.barMengHuan.setData(_loc4_.mengHuanDu,_loc4_.totalMengHuanDu);
         this.icon = param1.petSkin;
      }
      
      public function destroy() : void
      {
         if(this._petMovie)
         {
            if(this._petMovie.parent)
            {
               this.removeChild(this._petMovie);
            }
            API.customHander.removeTick(this._petMovie);
            this._petMovie = null;
         }
         while(numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      public function set icon(param1:int) : void
      {
         if(this._petMovie)
         {
            if(this._petMovie.parent)
            {
               this.removeChild(this._petMovie);
            }
            API.customHander.removeTick(this._petMovie);
            this._petMovie = null;
         }
         this._petMovie = new PetSprite(this);
         this._petMovie.skin = param1;
         this._petMovie.setAction(ActionPet.stand0);
         this._petMovie.render();
         this._petMovie.play();
         this._petMovie.mouseEnabled = this._petMovie.mouseChildren = false;
         this.addChild(this._petMovie);
         this._petMovie.x = (_width - 60) / 2 + 30;
         this._petMovie.y = this.equip2.y + this.equip2.height - 5;
         API.customHander.addTick(this._petMovie);
      }
      
      override protected function updateDisplayList() : void
      {
         super.updateDisplayList();
         this.barMengHuan.x = (_width - 214) / 2;
         this.barMengHuan.y = _height - 20;
         this.equip1.x = UIConfig.CONTENT_GAP;
         this.equip1.y = 10;
         this.equip2.x = this.equip1.x;
         this.equip3.x = _width - this.equip3.width - UIConfig.CONTENT_GAP;
         this.equip3.y = this.equip1.y;
         this.equip4.x = this.equip3.x;
         if(this._viewType == LARGE)
         {
            this.equip2.y = this.equip1.y + this.equip1.height + 17;
         }
         else
         {
            this.equip2.y = this.equip1.y + this.equip1.height + 5;
         }
         if(this._petMovie)
         {
            this._petMovie.y = this.equip2.y + this.equip2.height - 5;
         }
         this.equip5.y = this.equip4.y = this.equip2.y;
         this.equip5.x = this.equip2.x + this.equip2.width + 5;
      }
      
      public function getEquipByPosition(param1:int) : SimpleItemCell
      {
         switch(param1)
         {
            case EquipmentPosition.PetA:
               return this.equip1;
            case EquipmentPosition.PetB:
               return this.equip4;
            case EquipmentPosition.PetC:
               return this.equip3;
            case EquipmentPosition.PetD:
               return this.equip2;
            case EquipmentPosition.PetE:
               return this.equip5;
            default:
               return null;
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         this.equip1 = new SimpleItemCell(false);
         this.equip2 = new SimpleItemCell(false);
         this.equip3 = new SimpleItemCell(false);
         this.equip4 = new SimpleItemCell(false);
         this.equip5 = new SimpleItemCell(false);
         this.equip1.nameField.text = CN.PET_EQUIP_STRS[0];
         this.equip2.nameField.text = CN.PET_EQUIP_STRS[1];
         this.equip3.nameField.text = CN.PET_EQUIP_STRS[2];
         this.equip4.nameField.text = CN.PET_EQUIP_STRS[3];
         this.equip5.nameField.text = CN.PET_EQUIP_STRS[4];
         this.equip1.position = EquipmentPosition.PetA;
         this.equip2.position = EquipmentPosition.PetD;
         this.equip3.position = EquipmentPosition.PetC;
         this.equip4.position = EquipmentPosition.PetB;
         this.equip5.position = EquipmentPosition.PetE;
         this.addChild(this.equip1);
         this.addChild(this.equip2);
         this.addChild(this.equip3);
         this.addChild(this.equip4);
         this.addChild(this.equip5);
         this.barMengHuan = new MBarExpF();
         this.barMengHuan.showTitle = false;
         this.barMengHuan.width = 114;
         this.addChild(this.barMengHuan);
         this.barMengHuan.setData(0,0);
      }
   }
}

