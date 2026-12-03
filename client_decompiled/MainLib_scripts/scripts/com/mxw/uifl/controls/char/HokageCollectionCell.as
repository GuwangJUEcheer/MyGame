package com.mxw.uifl.controls.char
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.roles.avatar.CharacterSprite;
   import com.mxw.roles.avatar.PetSprite;
   import com.mxw.roles.enums.ActionPet;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.managers.DragManager;
   import com.mxw.uifl.controls.component.SimpleItemCell;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class HokageCollectionCell extends Sprite
   {
      
      public static const WIDTH:int = 122;
      
      public static const HEIGHT:int = 132;
      
      private var _itemId:int;
      
      private var _category:String;
      
      private var _isCollected:Boolean;
      
      private var _readOnly:Boolean = false;
      
      private var _iconCell:SimpleItemCell;
      
      private var _previewHolder:Sprite;
      
      private var _nameLabel:MGlowLabel;
      
      private var _stateLabel:MGlowLabel;
      
      private var _charmBadge:Sprite;
      
      private var _charmLabel:MGlowLabel;
      
      private var _charSprite:CharacterSprite;
      
      private var _petSprite:PetSprite;
      
      public function HokageCollectionCell()
      {
         super();
         this.init();
      }
      
      public function get itemId() : int
      {
         return this._itemId;
      }
      
      public function setReadOnly(param1:Boolean) : void
      {
         this._readOnly = param1;
         this.buttonMode = !param1;
         this.useHandCursor = !param1;
      }
      
      public function setCellData(param1:int, param2:String, param3:Boolean) : void
      {
         var _loc4_:int = this.getCharmValue(param1);
         this._itemId = param1;
         this._category = param2;
         this._isCollected = param3;
         this._nameLabel.text = StringTool.getItemString(param1);
         this._nameLabel.color = param3 ? UIConfig.UI_GREEN : UIConfig.UI_ORANGE;
         this._stateLabel.text = param3 ? "已收集" : "未收集";
         this._stateLabel.color = param3 ? UIConfig.UI_GREEN : 10066329;
         this.alpha = param3 ? 1 : 0.82;
         this.drawCellBg(param3);
         try
         {
            this._iconCell.itemData = ItemFactory.createSingleItem(param1);
            this._iconCell.alpha = param3 ? 1 : 0.35;
         }
         catch(error:Error)
         {
            this._iconCell.setIcon(null);
         }
         this.clearPreview();
         if(param3)
         {
            try
            {
               this.updatePreview();
            }
            catch(error:Error)
            {
               this.clearPreview();
            }
         }
         this.updateCharmBadge(param3 ? _loc4_ : 0);
      }
      
      public function dispose() : void
      {
         this.removeEventListener(MouseEvent.CLICK,this.onCellClick);
         this.clearPreview();
      }
      
      private function init() : void
      {
         this.drawCellBg(false);
         this._iconCell = new SimpleItemCell(false);
         this._iconCell.x = 6;
         this._iconCell.y = 6;
         this._iconCell.mouseEnabled = true;
         this._iconCell.mouseChildren = true;
         addChild(this._iconCell);
         this._charmBadge = new Sprite();
         this._charmBadge.x = WIDTH - 42;
         this._charmBadge.y = 6;
         this._charmBadge.mouseEnabled = false;
         this._charmBadge.mouseChildren = false;
         addChild(this._charmBadge);
         this._charmLabel = new MGlowLabel();
         this._charmLabel.setSize(38,16);
         this._charmLabel.setPosition(0,0);
         this._charmLabel.adjustContent = false;
         this._charmLabel.align = "center";
         this._charmLabel.color = 16773836;
         this._charmBadge.addChild(this._charmLabel);
         this._charmBadge.visible = false;
         this._previewHolder = new Sprite();
         this._previewHolder.x = 73;
         this._previewHolder.y = 98;
         this._previewHolder.mouseEnabled = false;
         this._previewHolder.mouseChildren = false;
         addChild(this._previewHolder);
         this._nameLabel = new MGlowLabel();
         this._nameLabel.setSize(WIDTH - 8,18);
         this._nameLabel.setPosition(4,104);
         this._nameLabel.align = "center";
         this._nameLabel.adjustContent = false;
         addChild(this._nameLabel);
         this._stateLabel = new MGlowLabel();
         this._stateLabel.setSize(WIDTH - 8,18);
         this._stateLabel.setPosition(4,116);
         this._stateLabel.align = "center";
         this._stateLabel.adjustContent = false;
         addChild(this._stateLabel);
         this.buttonMode = true;
         this.useHandCursor = true;
         this.addEventListener(MouseEvent.CLICK,this.onCellClick);
      }
      
      private function drawCellBg(param1:Boolean) : void
      {
         graphics.clear();
         graphics.lineStyle(1,param1 ? 42495 : 5526612,1);
         graphics.beginFill(param1 ? 1712926 : 789516,0.88);
         graphics.drawRect(0,0,WIDTH,HEIGHT);
         graphics.endFill();
      }
      
      private function onCellClick(param1:MouseEvent) : void
      {
         if(DragManager.getInstance().dragData != null)
         {
            return;
         }
         if(this._readOnly)
         {
            return;
         }
         if(!this._isCollected)
         {
            return;
         }
         var _loc2_:String = StringTool.getItemString(this._itemId);
         var _loc3_:int = this._category == HokageCollectionPanel.CATEGORY_PET ? 1 : 0;
         var _loc4_:int = this._itemId;
         if(this._category == HokageCollectionPanel.CATEGORY_ROLE)
         {
            HokageCollectionPanel.showTransformPrompt(this,_loc2_,_loc4_,_loc3_);
         }
         else
         {
            HokageCollectionPanel.showRemovePrompt(this,_loc2_,_loc4_,_loc3_);
         }
      }
      
      private function updatePreview() : void
      {
         var _loc1_:Object = PicTool.getItemObject(this._itemId);
         var _loc2_:int = int(ObjectAccessor.getFromObject(_loc1_,["info","face"]));
         this.clearPreview();
         if(_loc2_ <= 0)
         {
            return;
         }
         if(this._category == HokageCollectionPanel.CATEGORY_PET)
         {
            this._petSprite = new PetSprite(this._previewHolder);
            this._petSprite.skin = _loc2_;
            this._petSprite.setAction(ActionPet.stand0);
            this._petSprite.render();
            this._petSprite.play();
            this._petSprite.mouseEnabled = this._petSprite.mouseChildren = false;
            this._petSprite.scaleX = this._petSprite.scaleY = 0.78;
            this._petSprite.x = 0;
            this._petSprite.y = 8;
            this._previewHolder.addChild(this._petSprite);
            API.customHander.addTick(this._petSprite);
         }
         else
         {
            this._charSprite = API.characterHandler.getCharAliveLookJustFace(_loc2_) as CharacterSprite;
            if(this._charSprite)
            {
               this._charSprite.scaleX = this._charSprite.scaleY = 0.72;
               this._charSprite.x = 0;
               this._charSprite.y = 10;
               this._previewHolder.addChild(this._charSprite);
               API.customHander.addTick(this._charSprite);
            }
         }
      }
      
      private function clearPreview() : void
      {
         if(this._charSprite)
         {
            API.customHander.removeTick(this._charSprite);
            if(this._charSprite.parent)
            {
               this._charSprite.parent.removeChild(this._charSprite);
            }
            this._charSprite = null;
         }
         if(this._petSprite)
         {
            API.customHander.removeTick(this._petSprite);
            if(this._petSprite.parent)
            {
               this._petSprite.parent.removeChild(this._petSprite);
            }
            this._petSprite.destroy();
            this._petSprite = null;
         }
      }
      
      private function getCharmValue(param1:int) : int
      {
         var _loc2_:Object = PicTool.getItemObject(param1);
         var _loc3_:int = int(ObjectAccessor.getFromObject(_loc2_,["info","mlsource"]));
         if(_loc3_ <= 0 && _loc2_ != null && _loc2_.hasOwnProperty("mlsource"))
         {
            _loc3_ = int(_loc2_.mlsource);
         }
         return _loc3_;
      }
      
      private function updateCharmBadge(param1:int) : void
      {
         this._charmBadge.visible = param1 > 0;
         if(!this._charmBadge.visible)
         {
            return;
         }
         this._charmBadge.graphics.clear();
         this._charmBadge.graphics.lineStyle(1,13434828,0.95);
         this._charmBadge.graphics.beginFill(1840913,0.96);
         this._charmBadge.graphics.drawRoundRect(0,0,38,16,8,8);
         this._charmBadge.graphics.endFill();
         this._charmLabel.text = "+" + param1;
      }
   }
}

