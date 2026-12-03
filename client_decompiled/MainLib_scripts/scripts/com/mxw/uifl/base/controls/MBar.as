package com.mxw.uifl.base.controls
{
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import gs.TweenLite;
   
   public class MBar extends Sprite
   {
      
      private var _total:Number;
      
      public var mLabel:MLabel;
      
      private var _showPercent:Boolean;
      
      public var _isShowBar:Boolean = true;
      
      private var _toolTipName:String;
      
      public var bar:Sprite;
      
      public var maskMc:Sprite;
      
      private var _toolTip:MToolTipText;
      
      public var tf:TextField;
      
      public var barBg:Sprite;
      
      private var _current:Number;
      
      public var label:TextField;
      
      public function MBar(param1:int = 10)
      {
         super();
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.bold = true;
         if(this.label)
         {
            this.mLabel = BaseUtil.getLabel(this.label.text,this.label.textColor);
            this.mLabel.adjustContent = false;
            this.mLabel.width = param1;
            this.mLabel.x = this.label.x;
            this.mLabel.y = this.label.y - 2;
            addChild(this.mLabel);
            if(this.label.text.length > 0)
            {
               this.label.text = "";
               this.mLabel.textFormat = _loc2_;
            }
         }
         if(this.tf)
         {
            this.tf.height = 18;
            this.tf.filters = BaseUtil.getGlowFilter();
         }
      }
      
      public function set labelText(param1:String) : void
      {
         var _loc2_:TextField = new TextField();
         _loc2_.autoSize = TextFieldAutoSize.LEFT;
         _loc2_.text = param1;
         this.mLabel.text = param1;
      }
      
      public function get total() : Number
      {
         return this._total;
      }
      
      override public function set width(param1:Number) : void
      {
         var _loc2_:int = this.barBg.width - this.bar.width;
         var _loc3_:int = this.barBg.width - this.maskMc.width;
         this.tf.width = this.barBg.width = param1;
         this.bar.width = param1 - _loc2_;
         this.maskMc.width = param1 - _loc3_;
      }
      
      public function set showPercent(param1:Boolean) : void
      {
         this._showPercent = param1;
      }
      
      public function setBarStartXToZero() : void
      {
         if(this.label)
         {
            this.mLabel.text = "";
         }
         this.barBg.x = this.tf.x = 0;
         this.bar.x = this.barBg.width - this.bar.width >> 1;
         this.maskMc.x = this.barBg.width - this.maskMc.width >> 1;
      }
      
      public function set labelFormat(param1:TextFormat) : void
      {
         if(this.mLabel)
         {
            this.mLabel.textFormat = param1;
         }
         if(this.label)
         {
            this.label.defaultTextFormat = param1;
            this.label.setTextFormat(param1);
         }
      }
      
      private function getTooltipInfo() : String
      {
         return this._toolTipName + "：" + this._current + "/" + this._total + " ";
      }
      
      public function setToolTip(param1:String = "") : void
      {
         if(!this._toolTip)
         {
            this._toolTipName = param1;
            this._toolTip = MToolTipText.createToolTip(stage,this,this.getTooltipInfo());
         }
      }
      
      public function setData(param1:Number, param2:Number, param3:String = "") : void
      {
         var _loc4_:Number = NaN;
         if(param1 == this._current && param2 == this._total)
         {
            return;
         }
         if(param1 > param2)
         {
            param1 = param2;
         }
         this._current = param1;
         this._total = param2;
         if(this._isShowBar)
         {
            _loc4_ = param2 > 0 ? param1 / param2 : 1;
         }
         else
         {
            _loc4_ = param2 > 0 ? param1 / param2 : 0;
         }
         var _loc5_:int = this.barBg.x + (this.barBg.width - this.bar.width >> 1) - int(this.bar.width * (1 - _loc4_));
         if(this.tf)
         {
            if(param3)
            {
               this.tf.text = param3;
            }
            else if(!this._showPercent)
            {
               if(param1 == -1 || param2 == -1)
               {
                  this.tf.text = "?/?";
                  return;
               }
               this.tf.text = param1 + "/" + param2;
            }
            else
            {
               this.tf.text = Math.round(Number(_loc4_.toFixed(2)) * 100) + "%";
            }
         }
         TweenLite.to(this.bar,0.5,{"x":_loc5_});
         if(this._toolTip)
         {
            this._toolTip.text = this.getTooltipInfo();
         }
      }
      
      public function updateHpBy(param1:int) : void
      {
         var _loc2_:int = Math.max(this._current + param1,0);
         _loc2_ = Math.min(_loc2_,this._total);
         this.setData(_loc2_,this._total);
      }
      
      public function setLabelWidth(param1:int) : void
      {
         this.mLabel.width = param1;
         if(this.barBg)
         {
            this.barBg.x = Math.round(this.mLabel.width);
         }
         if(this.tf)
         {
            this.tf.x = Math.round(this.mLabel.width);
         }
         if(this.bar)
         {
            this.bar.x = Math.round(this.mLabel.width + (this.barBg.width - this.bar.width >> 1));
         }
         if(this.maskMc)
         {
            this.maskMc.x = Math.round(this.mLabel.width + (this.barBg.width - this.maskMc.width >> 1)) + 1;
         }
      }
      
      public function set showTitle(param1:Boolean) : void
      {
         if(param1)
         {
            if(Boolean(this.mLabel) && !this.mLabel.parent)
            {
               addChild(this.mLabel);
            }
         }
         else if(Boolean(this.mLabel) && Boolean(this.mLabel.parent))
         {
            removeChild(this.mLabel);
         }
      }
      
      public function get current() : Number
      {
         return this._current;
      }
   }
}

