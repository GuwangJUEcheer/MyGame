package com.mxw.uifl.controls.mystery
{
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.events.MSpriteEvent;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.prize.PrizeItemCell;
   import flash.display.Sprite;
   import flash.events.Event;
   
   public class MysteryCell extends Sprite
   {
      
      private var _ybIcon:Sprite;
      
      private var _paneSkin:Sprite;
      
      private var _dqIcon:Sprite;
      
      public var buyItemFun:Function;
      
      private var _itemPrize:MGlowLabel;
      
      private var _data:MysteryItemInfo;
      
      private var _prizeIcon:Sprite;
      
      private var _itemCell:PrizeItemCell;
      
      private var _itemName:MGlowLabel;
      
      public function MysteryCell()
      {
         var _loc1_:Sprite = null;
         super();
         this._paneSkin = new MPane_background();
         this._paneSkin.width = 120;
         this._paneSkin.height = 50;
         addChild(this._paneSkin);
         this._itemCell = new PrizeItemCell();
         this._itemCell.x = this._paneSkin.x + 4;
         this._itemCell.y = (this._paneSkin.height - this._itemCell.height) / 2;
         addChild(this._itemCell);
         this._itemName = new MGlowLabel();
         this._itemName.adjustContent = false;
         this._itemName.setSize(70,20);
         this._itemName.setPosition(this._itemCell.x + this._itemCell.width,this._paneSkin.y + 4);
         this._itemName.color = UIConfig.UI_WHITE;
         addChild(this._itemName);
         this._prizeIcon = new Sprite();
         _loc1_ = BaseUtil.getImageText(CN.QUAN_ICON) as Sprite;
         _loc1_.x = 10;
         this._prizeIcon.addChild(_loc1_);
         var _loc2_:Sprite = new MIconGoldYuanBaoF();
         this._prizeIcon.addChild(_loc2_);
         this._prizeIcon.x = this._itemCell.x + this._itemCell.width + 2;
         this._prizeIcon.y = 27;
         addChild(this._prizeIcon);
         this._ybIcon = new MIconGoldYuanBaoF();
         this._ybIcon.x = this._prizeIcon.x;
         this._ybIcon.y = this._prizeIcon.y;
         addChild(this._ybIcon);
         this._dqIcon = BaseUtil.getImageText(CN.QUAN_ICON) as Sprite;
         this._dqIcon.x = this._prizeIcon.x;
         this._dqIcon.y = this._prizeIcon.y;
         addChild(this._dqIcon);
         this._prizeIcon.visible = this._ybIcon.visible = this._dqIcon.visible = false;
         this._itemPrize = new MGlowLabel();
         this._itemPrize.adjustContent = false;
         this._itemPrize.setSize(45,20);
         this._itemPrize.setPosition(this._prizeIcon.x + this._prizeIcon.width,this._prizeIcon.y - 2);
         addChild(this._itemPrize);
         this._itemCell.addEventListener(MSpriteEvent.MSPRITE_CLICK,this.buyItemHandler);
      }
      
      private function buyItemHandler(param1:Event) : void
      {
         if(this.data == null)
         {
            return;
         }
         this.buyItemFun(this.data.itemid,this.data.moneyType,this.data.yb);
      }
      
      public function setSelled() : void
      {
         this._itemPrize.color = UIConfig.UI_GREEN;
         this._itemPrize.text = LangUtil.get("MYSTERY_CELL_PRIZE_TXT");
      }
      
      public function get data() : MysteryItemInfo
      {
         return this._data;
      }
      
      public function setData(param1:MysteryItemInfo) : void
      {
         if(param1 == null)
         {
            return;
         }
         this._data = param1;
         this.resetCell();
         var _loc2_:ItemData = ItemFactory.createSingleItem(param1.itemid);
         _loc2_.count = param1.count;
         _loc2_.canTrade = false;
         this._itemCell.setCellValue(_loc2_);
         this._itemCell.setPic();
         this._itemName.text = _loc2_.name;
         this._itemPrize.text = param1.yb + "";
         this._itemPrize.color = UIConfig.UI_WHITE;
         this.buttonMode = true;
         this._prizeIcon.visible = this._ybIcon.visible = this._dqIcon.visible = false;
         if(param1.moneyType == 0)
         {
            this._ybIcon.visible = true;
         }
         else if(param1.moneyType == 1)
         {
            this._dqIcon.visible = true;
         }
         else if(param1.moneyType == 2)
         {
            this._prizeIcon.visible = true;
         }
      }
      
      public function destroy() : void
      {
         this._itemCell.removeEventListener(MSpriteEvent.MSPRITE_DOUBLE_CLICK,this.buyItemHandler);
         this._itemCell.removeData();
      }
      
      private function resetCell() : void
      {
         if(Boolean(this._itemCell.icon) && Boolean(this._itemCell.icon.parent))
         {
            this._itemCell.icon.parent.removeChild(this._itemCell.icon);
         }
         this._itemCell.removeToolTip();
      }
   }
}

