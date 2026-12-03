package com.mxw.uifl.biguan
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.PicTool;
   import com.mxw.uifl.base.controls.MCell;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   
   public class BiguanLingfuCell extends MCell
   {
      
      private var sellTf:MLabel;
      
      private var liJinIocn:Sprite;
      
      private var sourcePrice:MLabel;
      
      private var itemPrice:MLabel;
      
      private var yuanBaoIocn:Sprite;
      
      private var itemName:MLabel;
      
      private var iocnContaier:Sprite;
      
      public function BiguanLingfuCell()
      {
         super();
         this.iocnContaier = new MGrid_background();
         this.iocnContaier.x = 0;
         this.iocnContaier.y = 4;
         addChild(this.iocnContaier);
         this.yuanBaoIocn = new MIconGoldYuanBaoF();
         this.yuanBaoIocn.x = 130;
         this.yuanBaoIocn.y = 18;
         addChild(this.yuanBaoIocn);
         this.liJinIocn = BaseUtil.getImageText(CN.QUAN_ICON) as Sprite;
         this.liJinIocn.x = 143;
         this.liJinIocn.y = 16;
         addChildAt(this.liJinIocn,getChildIndex(this.yuanBaoIocn));
         this.itemName = BaseUtil.getLabel("",16777215,true);
         this.itemName.align = TextFieldAutoSize.LEFT;
         this.setMLable(this.itemName,45,-2,130,18);
         this.sellTf = BaseUtil.getLabel(CN.SALE_LABEL,16777215);
         this.setMLable(this.sellTf,45,14,40,18);
         this.itemPrice = BaseUtil.getLabel("",16777215,true);
         this.setMLable(this.itemPrice,80,16,50,18);
         this.sourcePrice = BaseUtil.getLabel("",16777215,true);
         this.setMLable(this.sourcePrice,45,30,130,18);
         this.liJinIocn.visible = false;
      }
      
      private function getPriceTFWidth(param1:String) : int
      {
         var _loc2_:TextField = new TextField();
         _loc2_.autoSize = TextFieldAutoSize.LEFT;
         _loc2_.multiline = false;
         _loc2_.text = param1;
         return _loc2_.width + 3;
      }
      
      override public function setIcon(param1:Boolean = false) : void
      {
         if(param1)
         {
            this.__showIcon(null);
         }
      }
      
      override protected function __showIcon(param1:Event) : void
      {
         icon.mouseEnabled = false;
         var _loc2_:Point = BaseUtil.getOrigin(this.iocnContaier.width,this.iocnContaier.height,icon.width,icon.height);
         icon.x = 3;
         icon.y = 3;
         this.iocnContaier.addChild(icon);
      }
      
      override public function removeData() : void
      {
         while(this.iocnContaier.numChildren > 1)
         {
            this.iocnContaier.removeChildAt(this.iocnContaier.numChildren - 1);
         }
         value = null;
         this.itemName.text = "";
         this.itemPrice.text = "";
         this.removeToolTip();
      }
      
      private function onDatReady(param1:Event) : void
      {
         if(value)
         {
            value.removeEventListener(ItemData.COMPELTE,this.onDatReady);
            this.showIcon();
         }
      }
      
      override public function setCellValue(param1:*) : void
      {
         this.removeData();
         if(param1)
         {
            value = param1 as ItemData;
            if(value.isDatReady)
            {
               this.showIcon();
            }
            else
            {
               value.addEventListener(ItemData.COMPELTE,this.onDatReady);
            }
         }
      }
      
      private function removeToolTip() : void
      {
         if(itemTooltip != null)
         {
            itemTooltip.removeTip();
            itemTooltip = null;
         }
      }
      
      override public function showToolTip() : void
      {
         var _loc1_:ItemData = null;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:Object = null;
         var _loc6_:int = 0;
         var _loc2_:int = ItemType.getTypeFromId(value.id);
         if(_loc2_ == ItemType.ZhuangBeiPlayer)
         {
            _loc1_ = ItemFactory.createSingleItem(value.id);
            _loc3_ = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
            _loc4_ = ObjectAccessor.getFromObject(_loc3_,["avatar","type"]);
            _loc5_ = ObjectAccessor.getFromObject(_loc3_,["avatar","value"]);
            _loc6_ = int(ItemFactory.SUB_ATTR_TYPES[ItemFactory.SUB_ATTR_TYPE_EN_NAMES.indexOf(_loc4_)]);
            _loc1_.baseAttrType = _loc6_;
            _loc1_.baseAttrValue = _loc5_;
         }
         else
         {
            _loc1_ = value;
         }
         itemTooltip = MToolTipItem.createToolTip(stage,this,_loc1_);
      }
      
      private function setMLable(param1:MLabel, param2:int, param3:int, param4:int, param5:int) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
      
      private function showIcon() : void
      {
         buttonMode = true;
         icon = PicTool.getItemPic(value.itemId);
         if(icon != null)
         {
            this.setIcon(true);
         }
         this.itemName.text = value.name;
         if(value.cashItemInfo)
         {
            this.itemPrice.text = BaseUtil.formatNumber(value.cashItemInfo.nowPrice);
            this.sourcePrice.htmlText = CN.replaceString(CN.BIGUAN_LINGFU_CELL_SOR_SOURCE_PRICE,BaseUtil.formatNumber(value.cashItemInfo.origPrice));
            this.sourcePrice.visible = value.cashItemInfo.origPrice != value.cashItemInfo.nowPrice;
         }
         this.itemPrice.width = this.getPriceTFWidth(this.itemPrice.text);
         this.yuanBaoIocn.x = Math.round(this.itemPrice.x + this.itemPrice.width);
         this.liJinIocn.x = this.yuanBaoIocn.x + 13;
         if(!this.sourcePrice.visible)
         {
            this.itemName.y = 6;
            this.sellTf.y = this.liJinIocn.y = this.itemPrice.y = 24;
            this.yuanBaoIocn.y = this.sellTf.y + 2;
         }
         this.liJinIocn.visible = value.cashItemInfo.isLiJin == 1;
         this.showToolTip();
      }
   }
}

