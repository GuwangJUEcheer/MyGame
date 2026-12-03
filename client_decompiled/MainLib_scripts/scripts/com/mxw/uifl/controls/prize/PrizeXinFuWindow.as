package com.mxw.uifl.controls.prize
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.controls.component.LeafBorder;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   
   public class PrizeXinFuWindow extends MUIComponent
   {
      
      public static const EACH:String = "EACH";
      
      public static const RANK:String = "RANK";
      
      private var _cellContainer:Sprite;
      
      private var _cell2s:Array;
      
      private var _cell1s:Array;
      
      private var _leafBorder:LeafBorder;
      
      private var _descField:TextArea2;
      
      private var _data:Object;
      
      public function PrizeXinFuWindow()
      {
         super();
      }
      
      public function setData(param1:Object) : void
      {
         var _loc4_:PrizeItem = null;
         if(!param1)
         {
            return;
         }
         this._data = param1;
         var _loc2_:int = int(this._cell1s.length);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this._cell1s[_loc3_];
            _loc4_.updateButtonState(this._data.detailEach[_loc4_.itemData.id],this._data.cashbindRemaining);
            _loc3_++;
         }
         _loc2_ = int(this._cell2s.length);
         _loc3_ = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = this._cell2s[_loc3_];
            _loc4_.updateButtonState(this._data.detailRank[_loc4_.itemData.id]);
            _loc3_++;
         }
      }
      
      public function update() : void
      {
         if(this._data != API.dataCenter.xinFuData)
         {
            this.setData(API.dataCenter.xinFuData);
         }
      }
      
      override protected function createChildren() : void
      {
         super.createChildren();
         setSize(458,318);
         this._descField = new TextArea2(UIConfig.UI_GREEN);
         this._descField.horizontalAlign = true;
         this._descField.algin = "center";
         this._descField.hasGlow = true;
         this._descField.paddingV = 0;
         this._descField.setSize(_width,60);
         this._descField.leading = 2;
         this._descField.text = LangUtil.get("PRIZEXINFU_DESC");
         addChild(this._descField);
         var _loc1_:DisplayObject = new LineHPicF();
         _loc1_.width = _width - UIConfig.BORDER_GAP * 2;
         _loc1_.x = UIConfig.BORDER_GAP;
         _loc1_.y = this._descField.y + 40;
         addChild(_loc1_);
         this._leafBorder = new LeafBorder(30);
         this._leafBorder.setSize(_loc1_.width,_height - _loc1_.y - 22);
         this._leafBorder.setPosition(_loc1_.x,_loc1_.y + 22);
         this._leafBorder.labelText = LangUtil.get("PRIZEXINFU_TITLE");
         addChild(this._leafBorder);
         this._cellContainer = new Sprite();
         this._cellContainer.x = this._leafBorder.x + UIConfig.CONTENT_GAP;
         this._cellContainer.y = this._leafBorder.y + 8;
         addChild(this._cellContainer);
         this.createCell();
         this.update();
      }
      
      public function createCell() : void
      {
         var _loc4_:Object = null;
         var _loc5_:String = null;
         var _loc6_:Object = null;
         var _loc7_:PrizeItem = null;
         var _loc8_:PrizeItem = null;
         var _loc9_:Object = null;
         var _loc10_:PrizeItem = null;
         while(this._cellContainer.numChildren > 0)
         {
            _loc7_ = this._cellContainer.removeChildAt(0) as PrizeItem;
            _loc7_.destroy();
         }
         var _loc1_:Object = ImgUtil.getImg(ImgType.CzHuodong,"_xinfu");
         this._cell1s = new Array();
         this._cell2s = new Array();
         var _loc2_:Number = 0;
         var _loc3_:int = 1;
         _loc4_ = _loc1_.actions["each"];
         for(_loc5_ in _loc4_)
         {
            _loc8_ = new PrizeItem(_loc3_);
            _loc8_.y = _loc2_;
            this._cellContainer.addChild(_loc8_);
            _loc9_ = _loc4_[_loc5_];
            _loc9_.id = _loc5_;
            _loc8_.setData(_loc9_,EACH);
            _loc2_ += 68;
            this._cell1s.push(_loc8_);
            _loc3_++;
         }
         _loc6_ = _loc1_.actions["rank"];
         for(_loc5_ in _loc6_)
         {
            _loc10_ = new PrizeItem(_loc3_);
            _loc10_.y = _loc2_;
            this._cellContainer.addChild(_loc10_);
            _loc9_ = _loc6_[_loc5_];
            _loc9_.id = _loc5_;
            _loc6_[_loc5_].id = _loc5_;
            _loc10_.setData(_loc9_,RANK);
            _loc2_ += 88;
            this._cell2s.push(_loc10_);
            _loc3_++;
         }
         _height = this._cellContainer.y + _loc2_;
         this._leafBorder.height = _loc2_ + 11;
      }
   }
}

import com.mxw.common.API;
import com.mxw.common.data.items.ItemData;
import com.mxw.common.data.items.ItemFactory;
import com.mxw.common.gameCommon.language.CN;
import com.mxw.common.tools.LangUtil;
import com.mxw.common.tools.PicTool;
import com.mxw.common.ui.UIConfig;
import com.mxw.uifl.base.controls.MButton3;
import com.mxw.uifl.base.controls.MGlowLabel;
import com.mxw.uifl.base.controls.MLabel;
import com.mxw.uifl.base.controls.MTextInput2;
import com.mxw.uifl.base.controls.tips.MToolTipText;
import com.mxw.uifl.base.utils.BaseUtil;
import com.mxw.uifl.controls.component.SimpleItemCell;
import flash.display.DisplayObject;
import flash.display.Sprite;
import flash.events.MouseEvent;

class PrizeItem extends Sprite
{
   
   private var _lingQuBtn:MButton3;
   
   private var _dianQuanLabel:MLabel;
   
   private var _index:int;
   
   private var _type:String;
   
   private var _lingQuLabel:MLabel;
   
   public var itemData:Object;
   
   private var _countInpt:MTextInput2;
   
   private var _cash:Number;
   
   private var _statusData:Object;
   
   private var _titleLabel:MLabel;
   
   private var _descLabel:MLabel;
   
   public function PrizeItem(param1:int)
   {
      super();
      this._index = param1;
      this._titleLabel = BaseUtil.getLabel("",UIConfig.UI_YELLOW);
      this._titleLabel.adjustContent = false;
      this._titleLabel.width = 420;
      addChild(this._titleLabel);
      this._descLabel = BaseUtil.getLabel("",UIConfig.UI_GREEN);
      this._descLabel.adjustContent = false;
      this._descLabel.width = 400;
      this._descLabel.setPosition(12,18);
      addChild(this._descLabel);
      this._lingQuBtn = BaseUtil.getButton(LangUtil.get("PRIZE_GET_BTN"));
      this._lingQuBtn.isScale9Grid = false;
      this._lingQuBtn.width = UIConfig.btn_width_four;
      this._lingQuBtn.x = 358;
      this._lingQuBtn.y = 42;
      addChild(this._lingQuBtn);
      this._lingQuBtn.addEventListener(MouseEvent.CLICK,this.clickHandler);
   }
   
   public function destroy() : void
   {
      var _loc1_:DisplayObject = null;
      this._lingQuBtn.removeEventListener(MouseEvent.CLICK,this.clickHandler);
      while(numChildren > 0)
      {
         _loc1_ = removeChildAt(0);
         if(_loc1_ is SimpleItemCell)
         {
            SimpleItemCell(_loc1_).destroy();
         }
      }
   }
   
   public function updateButtonState(param1:Object, param2:Number = 0) : void
   {
      this._statusData = param1;
      this._cash = param2;
      if(this._type == "EACH")
      {
         this._countInpt.text = this._cash + "";
      }
      if(this._statusData.curr >= this._statusData.count && this._statusData.count > 0)
      {
         this._lingQuBtn.enabled = false;
         this._lingQuBtn.text = LangUtil.get("PRIZE_GETED");
      }
      else
      {
         this._lingQuBtn.enabled = true;
         this._lingQuBtn.text = LangUtil.get("PRIZE_GET_BTN");
      }
   }
   
   private function clickHandler(param1:MouseEvent) : void
   {
      if(this._statusData.count == 0)
      {
         API.ui.addNotice(LangUtil.get("PRIZEXINFU_NOENOUGH_CONDITION"));
         return;
      }
      API.client.requestCzHuodong_gainXf(this._type,this.itemData.id);
   }
   
   public function setData(param1:Object, param2:String) : void
   {
      var _loc3_:Number = NaN;
      var _loc4_:Object = null;
      var _loc5_:SimpleItemCell = null;
      var _loc6_:ItemData = null;
      var _loc7_:String = null;
      this.itemData = param1;
      this._type = param2;
      if(this._type == "EACH")
      {
         this._lingQuLabel = BaseUtil.getLabel(LangUtil.get("PRIZEXINFU_LINGQU_DIAN_QUAN"),UIConfig.UI_YELLOW);
         this._lingQuLabel.setPosition(12,40);
         addChild(this._lingQuLabel);
         this._countInpt = new MTextInput2();
         this._countInpt.enableInput = false;
         this._countInpt.align = "center";
         this._countInpt.width = 44;
         this._countInpt.text = " ";
         this._countInpt.setPosition(this._lingQuLabel.x + this._lingQuLabel.width,40);
         addChild(this._countInpt);
         this._lingQuBtn.text = LangUtil.get("PRIZE_GET_BTN");
         this._dianQuanLabel = new MGlowLabel();
         this._dianQuanLabel.setPosition(this._countInpt.x + this._countInpt.width,this._lingQuLabel.y);
         addChild(this._dianQuanLabel);
         this._dianQuanLabel.text = LangUtil.get("DIANJUAN").substr(0,2);
      }
      else
      {
         _loc3_ = 12;
         for each(_loc4_ in this.itemData.items)
         {
            _loc5_ = new SimpleItemCell(true);
            _loc6_ = ItemFactory.createSingleItem(_loc4_.id);
            _loc6_.count = _loc4_.count;
            _loc6_.canTrade = _loc4_.bind == 0 ? true : false;
            if(_loc4_.bind == 2)
            {
               _loc7_ = "";
               if(_loc4_.cash > 0)
               {
                  _loc7_ += CN.COIN + "：" + _loc4_.cash;
               }
               if(_loc4_.cashbind > 0)
               {
                  if(_loc7_)
                  {
                     _loc7_ += "<br/>";
                  }
                  _loc7_ += CN.DIANJUAN + _loc4_.cashbind;
               }
               if(_loc4_.meso > 0)
               {
                  if(_loc7_)
                  {
                     _loc7_ += "<br/>";
                  }
                  _loc7_ += CN.MONEY + _loc4_.meso;
               }
               _loc5_.setIcon(PicTool.getItemPic(_loc4_.id,PicTool.ICON));
               _loc5_.setToolTip(MToolTipText.createToolTip(API.stage,_loc5_,_loc7_));
            }
            else
            {
               _loc5_.itemData = _loc6_;
            }
            _loc5_.label = _loc4_.count + "";
            _loc5_.x = _loc3_;
            _loc5_.y = 44;
            addChild(_loc5_);
            _loc3_ += 45;
         }
      }
      this._titleLabel.text = this._index + "." + this.itemData.name;
      this._descLabel.text = this.itemData.desc;
   }
}
