package com.mxw.uifl.controls.kunChong
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.base.controls.tips.MToolTipItem;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   
   public class KunChongCell extends Sprite
   {
      
      private var _bgSkin:DisplayObject;
      
      private var _nameLabel:MLabel;
      
      public var position:int;
      
      private var _itemToolTip:MToolTip;
      
      private var _propLabel:MLabel;
      
      private var _strengthLabel:MLabel;
      
      private var _icon:MovieClip;
      
      private var _itemData:EqpData;
      
      public function KunChongCell()
      {
         super();
         this.createChildren();
      }
      
      private function getIconString(param1:int) : String
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"EquipSystem");
         _loc2_ = ObjectAccessor.getFromObject(_loc2_,["KunChong","attr"]);
         if(!_loc2_)
         {
            return "";
         }
         return _loc2_[param1]["pic"];
      }
      
      private function hideTooltip() : void
      {
         if(this._itemToolTip)
         {
            this._itemToolTip.removeTip();
            this._itemToolTip = null;
         }
      }
      
      public function destroy() : void
      {
         this.hideIcon();
         BaseUtil.removeAllChild(this);
      }
      
      public function get itemData() : EqpData
      {
         return this._itemData;
      }
      
      private function hideIcon() : void
      {
         this.hideTooltip();
         if(Boolean(this._bgSkin) && Boolean(this._bgSkin.parent))
         {
            removeChild(this._bgSkin);
            this._bgSkin = null;
         }
         this._bgSkin = new UISwfMovieClipAgent("UISwf_KunChongUI_ItemSkin0",true).mcIgnoreLoading;
         addChildAt(this._bgSkin,0);
         this._nameLabel.text = " ";
         this._propLabel.text = " ";
         this._strengthLabel.text = " ";
         if(Boolean(this._icon) && Boolean(this._icon.parent))
         {
            removeChild(this._icon);
            this._icon = null;
         }
      }
      
      private function showIcon() : void
      {
         this.hideTooltip();
         if(Boolean(this._bgSkin) && Boolean(this._bgSkin.parent))
         {
            removeChild(this._bgSkin);
            this._bgSkin = null;
         }
         var _loc1_:String = "UISwf_KunChongUI_ItemSkin" + (this._itemData.aptitude == 0 ? 1 : this._itemData.aptitude);
         var _loc2_:uint = uint(EqpData.APTITUDE_COLORS[this._itemData.aptitude]);
         this._bgSkin = new UISwfMovieClipAgent(_loc1_,true).mcIgnoreLoading;
         addChildAt(this._bgSkin,0);
         this._nameLabel.color = this._propLabel.color = this._strengthLabel.color = _loc2_;
         this._nameLabel.text = StringTool.getItemString(this._itemData.id) + "+" + this._itemData.strengthLevel;
         this._propLabel.text = ItemFactory.SUB_ATTR_TYPE_NAMES[ItemFactory.SUB_ATTR_TYPES.indexOf(this._itemData.baseAttrType)] + " +" + this._itemData.baseAttrValue;
         this._strengthLabel.text = LangUtil.get("KUNCHONG_CELL_ZHUIJIA") + ItemFactory.SUB_ATTR_TYPE_NAMES[ItemFactory.SUB_ATTR_TYPES.indexOf(this._itemData.baseAttrType)] + " +" + this._itemData.strengthValue;
         this._nameLabel.x = (64 - this._nameLabel.width) / 2;
         this._propLabel.x = (64 - this._propLabel.width) / 2;
         this._strengthLabel.x = (64 - this._strengthLabel.width) / 2;
         if(Boolean(this._icon) && Boolean(this._icon.parent))
         {
            removeChild(this._icon);
            this._icon = null;
         }
         this._icon = new UISwfMovieClipAgent(this.getIconString(this._itemData.id),true).mcIgnoreLoading;
         this._icon.mouseChildren = this._icon.mouseEnabled = false;
         addChild(this._icon);
         this._itemToolTip = MToolTipItem.createToolTip(stage,this._bgSkin,this._itemData);
      }
      
      public function set itemData(param1:EqpData) : void
      {
         this._itemData = param1;
         if(this._itemData)
         {
            this.showIcon();
         }
         else
         {
            this.hideIcon();
         }
      }
      
      private function createChildren() : void
      {
         this._bgSkin = new UISwfMovieClipAgent("UISwf_KunChongUI_ItemSkin0",true).mcIgnoreLoading;
         addChild(this._bgSkin);
         this._nameLabel = BaseUtil.getLabel("");
         this._nameLabel.y = -20;
         addChild(this._nameLabel);
         this._propLabel = BaseUtil.getLabel("");
         this._propLabel.y = 66;
         addChild(this._propLabel);
         this._strengthLabel = BaseUtil.getLabel("");
         this._strengthLabel.y = 86;
         addChild(this._strengthLabel);
      }
   }
}

